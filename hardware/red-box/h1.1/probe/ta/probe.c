/* SPDX-License-Identifier: MIT */
#include <tee_internal_api.h>
#include <tee_internal_api_extensions.h>
#include "red_box_h11.h"

/* Stateless, deliberately non-cryptographic test TA; no sensitive data. */
TEE_Result TA_CreateEntryPoint(void)
{
    return TEE_SUCCESS;
}

void TA_DestroyEntryPoint(void)
{
}

TEE_Result TA_OpenSessionEntryPoint(uint32_t types, TEE_Param params[4],
                                   void **session)
{
    (void)params;
    if (types != TEE_PARAM_TYPES(TEE_PARAM_TYPE_NONE, TEE_PARAM_TYPE_NONE,
                                 TEE_PARAM_TYPE_NONE, TEE_PARAM_TYPE_NONE))
        return TEE_ERROR_BAD_PARAMETERS;
    *session = NULL;
    return TEE_SUCCESS;
}

void TA_CloseSessionEntryPoint(void *session)
{
    (void)session;
}

TEE_Result TA_InvokeCommandEntryPoint(void *session, uint32_t command,
                                     uint32_t types, TEE_Param params[4])
{
    (void)session;
    if (command != RED_BOX_H11_CMD_PROBE)
        return TEE_ERROR_NOT_SUPPORTED;
    if (types != TEE_PARAM_TYPES(TEE_PARAM_TYPE_VALUE_INOUT,
                                 TEE_PARAM_TYPE_NONE, TEE_PARAM_TYPE_NONE,
                                 TEE_PARAM_TYPE_NONE))
        return TEE_ERROR_BAD_PARAMETERS;

    /* Only the declared synthetic request is allowed. No state or key use. */
    if (params[0].value.a != RED_BOX_H11_INPUT || params[0].value.b != 0)
        return TEE_ERROR_BAD_PARAMETERS;
    params[0].value.a = RED_BOX_H11_OUTPUT;
    IMSG("SASD-H11-PROBE: synthetic command executed");
    return TEE_SUCCESS;
}
