/* SPDX-License-Identifier: MIT */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <tee_client_api.h>
#include "red_box_h11.h"

/* Reject an unexpected result or a rejection that did not come from the TA. */
static int rejected(TEEC_Session *session, uint32_t command,
                    TEEC_Operation *operation, TEEC_Result expected)
{
    uint32_t origin = 0;
    TEEC_Result result = TEEC_InvokeCommand(session, command, operation,
                                            &origin);
    if (result != expected || origin != TEEC_ORIGIN_TRUSTED_APP) {
        fprintf(stderr, "Unexpected rejection: result=%#x origin=%#x\n",
                (unsigned)result, (unsigned)origin);
        return 0;
    }
    return 1;
}

int main(void)
{
    TEEC_UUID uuid = RED_BOX_H11_UUID;
    TEEC_Context context;
    TEEC_Session session;
    TEEC_Operation op = {0};
    uint32_t origin = 0;
    int status = EXIT_FAILURE;
    TEEC_Result result = TEEC_InitializeContext(NULL, &context);
    if (result != TEEC_SUCCESS) {
        fprintf(stderr, "InitializeContext failed: %#x\n", (unsigned)result);
        return status;
    }
    result = TEEC_OpenSession(&context, &session, &uuid, TEEC_LOGIN_PUBLIC,
                              NULL, NULL, &origin);
    if (result != TEEC_SUCCESS) {
        fprintf(stderr, "OpenSession failed: %#x origin=%#x\n",
                (unsigned)result, (unsigned)origin);
        goto finish_context;
    }

    /* A real invocation must return the expected fixed synthetic response. */
    op.paramTypes = TEEC_PARAM_TYPES(TEEC_VALUE_INOUT, TEEC_NONE,
                                    TEEC_NONE, TEEC_NONE);
    op.params[0].value.a = RED_BOX_H11_INPUT;
    result = TEEC_InvokeCommand(&session, RED_BOX_H11_CMD_PROBE, &op, &origin);
    if (result != TEEC_SUCCESS || op.params[0].value.a != RED_BOX_H11_OUTPUT ||
        op.params[0].value.b != 0) {
        fprintf(stderr, "Positive call failed: %#x\n", (unsigned)result);
        goto finish_session;
    }
    puts("H11 positive invocation: PASS");

    /* Correctly typed but invalid value, wrong parameter type, unknown command. */
    op = (TEEC_Operation){0};
    op.paramTypes = TEEC_PARAM_TYPES(TEEC_VALUE_INOUT, TEEC_NONE,
                                    TEEC_NONE, TEEC_NONE);
    op.params[0].value.a = RED_BOX_H11_INPUT + 1u;
    if (!rejected(&session, RED_BOX_H11_CMD_PROBE, &op, TEEC_ERROR_BAD_PARAMETERS))
        goto finish_session;
    puts("H11 invalid value: PASS");

    op = (TEEC_Operation){0};
    if (!rejected(&session, RED_BOX_H11_CMD_PROBE, &op, TEEC_ERROR_BAD_PARAMETERS))
        goto finish_session;
    puts("H11 invalid parameter types: PASS");

    op = (TEEC_Operation){0};
    if (!rejected(&session, 0xffffffffu, &op, TEEC_ERROR_NOT_SUPPORTED))
        goto finish_session;
    puts("H11 unknown command: PASS");

    puts("SASD-H11-PROBE: PASS");
    status = EXIT_SUCCESS;
finish_session:
    TEEC_CloseSession(&session);
finish_context:
    TEEC_FinalizeContext(&context);
    return status;
}
