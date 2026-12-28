# SPDX-License-Identifier: MIT
project(sasd_red_box_h11_probe C)
add_executable(sasd_red_box_h11_probe host/main.c)
target_include_directories(sasd_red_box_h11_probe PRIVATE ta/include)
target_compile_options(sasd_red_box_h11_probe PRIVATE -Wall -Wextra -Werror)
target_link_libraries(sasd_red_box_h11_probe PRIVATE teec)
install(TARGETS sasd_red_box_h11_probe DESTINATION ${CMAKE_INSTALL_BINDIR})
