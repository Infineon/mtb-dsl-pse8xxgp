################################################################################
# \file program.mk
#
# \brief
# This make file is called recursively and is used to build the
# resources file system. It is expected to be run from the example directory.
#
################################################################################
# \copyright
# Copyright (c) 2018-2026, Infineon Technologies AG, or an affiliate of
# Infineon Technologies AG. All rights reserved.
# SPDX-License-Identifier: Apache-2.0
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
################################################################################

ifeq ($(WHICHFILE),true)
$(info Processing $(lastword $(MAKEFILE_LIST)))
endif

_MTB_RECIPE__ADVANCED_PROGRAM_SUPPORTS_JLINK:=true
include $(MTB_TOOLS__RECIPE_DIR)/make/recipe/program_common.mk

_MTB_RECIPE__OPENOCD_DEBUG_PREFIX=$(_MTB_RECIPE__OPENOCD_CHIP_NAME).cm33 configure -rtos auto -rtos-wipe-on-reset-halt 1; gdb_breakpoint_override hard;

_MTB_RECIPE__OPENOCD_SYMBOL_IMG=$(_MTB_RECIPE__LAST_CONFIG_TARG_FILE)

# Used by defines.mk and recipe_ide.mk for Eclipse/IDE export
_MTB_RECIPE__COMBINE_SIGN_IDX=$(lastword $(MTB_COMBINE_SIGN_$(notdir $(realpath $(MTB_TOOLS__PRJ_DIR)))_HEX_FILES))

# Programming image selection (priority high to low):
# 1) User override (PROG_FILE)
# 2) Multi-core combined hex (_MTB_RECIPE__APP_HEX_FILE) — set only when MTB_APPLICATION_SUBPROJECTS is passed (qprogram flow)
# 3) Combiner-signer per-project hex (MTB_COMBINE_SIGN_<prj>_HEX_FILES) — used by qprogram_proj
# 4) Default: last built project hex
_MTB_RECIPE__OPENOCD_PROGRAM_IMG=$(or \
    $(PROG_FILE),\
    $(_MTB_RECIPE__APP_HEX_FILE),\
    $(MTB_COMBINE_SIGN_$(lastword $(MTB_COMBINE_SIGN_$(notdir $(realpath $(MTB_TOOLS__PRJ_DIR)))_HEX_FILES))_HEX_PATH),\
    $(_MTB_RECIPE__LAST_CONFIG_PROG_FILE))

ifneq ($(MTB_ERASE_EXT_MEM),)
# Extract address ranges from qspi_config.cfg
_MTB_RECIPE__JLINK_ERASE_EXT_MEM=$(shell awk '$$1 ~ /^[0-9]+$$/ && $$2 == "{addr" { \
                          for (k = 0; k < 2; k++) { \
                              s = tolower(k ? $$5 : $$3); sub(/^0x/, "", s); sub(/[^0-9a-f].*$$/, "", s); v[k] = 0; \
                              for (i = 1; i <= length(s); i++) v[k] = v[k] * 16 + index("0123456789abcdef", substr(s, i, 1)) - 1; \
                          } \
                          printf("Erase 0x%x, 0x%x|", v[0], v[0] + v[1] - 1); \
                          }' $(_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH)/qspi_config.cfg)

endif

ifeq ($(APPTYPE),ram)
_MTB_RECIPE__GDB_ARGS=$(MTB_TOOLS__RECIPE_DIR)/make/scripts/gdbinit_ram
_MTB_RECIPE__REGISTERS_CONFIGS=mww 0x52401240 0x80000000; mww 0x52401244 0x80000000; mww 0x52401248 0x80000000; \
								mww 0x52410070 0x00000010; mww 0x54004090 0x00000002; mww 0x54640008 0x0000001f; \
								mww 0x52413000 0x108; mww 0x54100000 0x108; mww 0x54101000 0x01010108; mww 0x54004110 0x00000001;
else
ifeq ($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR), JLink)
_MTB_RECIPE__GDB_ARGS=$(MTB_TOOLS__RECIPE_DIR)/make/scripts/gdbinit_jlink
else
_MTB_RECIPE__GDB_ARGS=$(MTB_TOOLS__RECIPE_DIR)/make/scripts/gdbinit
endif #($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR), JLink)
endif #($(APPTYPE),ram)

ifeq ($(APPTYPE),ram)
ifeq ($(filter erase,$(MAKECMDGOALS)),erase)
$(call mtb__error, Unable to proceed. program and erase is not supported for APPTYPE=$(APPTYPE))
endif #($(filter erase,$(MAKECMDGOALS)),erase)
endif #($(APPTYPE),ram)

ifeq ($(MTB_ERASE_EXT_MEM), 1)
_MTB_RECIPE__OPENOCD_ERASE_EXTERNAL_MEM=-s $(_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH) -c "$(_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER)"
endif

ifneq (,$(_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH))
_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH_CMD=-s $(_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH)
endif

_MTB_RECIPE__OPENOCD_ERASE_ARGS=$(_MTB_RECIPE__OPENOCD_SCRIPTS) $(_MTB_RECIPE__OPENOCD_ERASE_EXT_MEM) $(_MTB_RECIPE__OPENOCD_ERASE_EXTERNAL_MEM) -c "set DEBUG_CERTIFICATE $(CY_DBG_CERTIFICATE_PATH)" -c \
					"$(_MTB_RECIPE__OPENOCD_INTERFACE) $(_MTB_RECIPE__OPENOCD_BOARD); $(MTB_RECIPE__OPENOCD_PRETARGET_COMMAND); transport select $(_MTB_RECIPE__PROBE_INTERFACE); $(_MTB_RECIPE__OPENOCD_PROBE_SERIAL) $(_MTB_RECIPE__OPENOCD_TARGET) $(_MTB_RECIPE__OPENOCD_CUSTOM_COMMAND) $(_MTB_RECIPE__OPENOCD_ERASE)"
_MTB_RECIPE__OPENOCD_PROGRAM_ARGS=$(_MTB_RECIPE__OPENOCD_SCRIPTS) $(_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH_CMD) -c "$(_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER)" -c "set DEBUG_CERTIFICATE $(CY_DBG_CERTIFICATE_PATH)" -c \
					"$(_MTB_RECIPE__OPENOCD_INTERFACE) $(_MTB_RECIPE__OPENOCD_BOARD); $(MTB_RECIPE__OPENOCD_PRETARGET_COMMAND); transport select $(_MTB_RECIPE__PROBE_INTERFACE); $(_MTB_RECIPE__OPENOCD_PROBE_SERIAL) $(_MTB_RECIPE__OPENOCD_TARGET) $(_MTB_RECIPE__OPENOCD_CUSTOM_COMMAND) $(_MTB_RECIPE__OPENOCD_PROGRAM)"
_MTB_RECIPE__OPENOCD_DEBUG_ARGS=$(_MTB_RECIPE__OPENOCD_SCRIPTS) $(_MTB_RECIPE__OPENOCD_QSPI_CFG_PATH_CMD) -c "$(_MTB_RECIPE__OPENOCD_QSPI_FLASHLOADER)" -c "set DEBUG_CERTIFICATE $(CY_DBG_CERTIFICATE_PATH)" -c \
					"$(_MTB_RECIPE__OPENOCD_INTERFACE) $(_MTB_RECIPE__OPENOCD_BOARD); $(MTB_RECIPE__OPENOCD_PRETARGET_COMMAND); transport select $(_MTB_RECIPE__PROBE_INTERFACE); $(_MTB_RECIPE__OPENOCD_PROBE_SERIAL) $(_MTB_RECIPE__OPENOCD_TARGET) $(_MTB_RECIPE__OPENOCD_CUSTOM_COMMAND) $(_MTB_RECIPE__OPENOCD_DEBUG)"

_MTB_RECIPE__JLINK_DEBUG_ARGS=-if $(_MTB_RECIPE__PROBE_INTERFACE) -device $(_MTB_RECIPE__JLINK_DEVICE_CFG) -endian little -speed auto -port 2331 -swoport 2332 -telnetport 2333 -vd -ir -localhostonly 1 -singlerun -strict -timeout 0 -nogui

CY_QSPI_FLM_DIR_OUTPUT?=$(CY_QSPI_FLM_DIR)

# Advanced Programming extra arguments
# Use CY_DBG_CERTIFICATE_PATH if user-provided; otherwise default based on project structure.
_MTB_RECIPE__DBG_CERT_FOR_ADVANCED_PROGRAM:=$(CY_DBG_CERTIFICATE_PATH)
ifeq ($(_MTB_RECIPE__DBG_CERT_FOR_ADVANCED_PROGRAM),)
_MTB_RECIPE__DBG_CERT_FOR_ADVANCED_PROGRAM:=./packets/debug_token.bin
ifneq (,$(_MTB_RECIPE__IS_MULTI_CORE_APPLICATION))
_MTB_RECIPE__DBG_CERT_FOR_ADVANCED_PROGRAM:=../packets/debug_token.bin
endif
endif
_MTB_RECIPE__ADVANCED_PROGRAM_EXTRA_ARGS:=--debug-cert="$(call mtb__path_normalize,$(_MTB_RECIPE__DBG_CERT_FOR_ADVANCED_PROGRAM))" --qspi-flm "$(call mtb__path_normalize,$(patsubst %/,%,$(CY_QSPI_FLM_DIR_OUTPUT))/$(_MTB_RECIPE__OPENOCD_FLM_NAME))"

# For J-Link, mtb-programmer accepts the J-Link device alias in place of the MPN.
# --debug-cert and --qspi-flm are supported for J-Link as well, so the extra
# arguments are identical to the KitProg3 ones.
ifeq ($(_MTB_RECIPE__PROGRAM_INTERFACE_SUBDIR),JLink)
_MTB_RECIPE__ADVANCED_PROGRAM_MPN:=$(_MTB_RECIPE__JLINK_DEVICE_CFG_PROGRAM)
endif

################################################################################
# Include device specific programming makefile
################################################################################

include $(MTB_TOOLS__RECIPE_DIR)/make/recipe/program_pse8xxgp.mk
