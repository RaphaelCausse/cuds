#==============================================================================
# Makefile for examples of CUDS - C Utilities and Data Structures
# Author: Raphael CAUSSE
#==============================================================================

### Directories
DIR_SRC         := src
DIR_BIN         := bin
DIR_BIN_DEBUG   := $(DIR_BIN)/debug
DIR_BIN_RELEASE := $(DIR_BIN)/release

### Sources
SOURCES := \
	$(DIR_SRC)/hello.c \
	$(DIR_SRC)/sanitizers.c

### Targets
TARGETS_DEBUG   := $(patsubst $(DIR_SRC)/%.c,$(DIR_BIN_DEBUG)/%,$(SOURCES))
TARGETS_RELEASE := $(patsubst $(DIR_SRC)/%.c,$(DIR_BIN_RELEASE)/%,$(SOURCES))


#==============================================================================
# TOOLCHAIN
#==============================================================================

### C Compiler
CC := gcc

### C standard and warnings
CSTD := -std=c99
WARN := -Wall -Wextra -Wpedantic -Wconversion -Wshadow

### Extra flags to give to the C preprocessor (e.g. -I, -D, -U ...)
CPPFLAGS +=

### Build mode specific C preprocessor flags
CPPFLAGS_DEBUG   := -DDEBUG
CPPFLAGS_RELEASE := -DNDEBUG

### Extra flags to give to the C compiler
CFLAGS += $(CSTD) $(WARN) -fno-omit-frame-pointer

### Build mode specific C compiler flags
CFLAGS_DEBUG   := -O1 -g3
CFLAGS_RELEASE := -O2 -g
CFLAGS_SAN     := -fsanitize=address,undefined

### Extra flags given to the linker (e.g. -L ...)
LDFLAGS +=

### Build mode specific linker flags	
LDFLAGS_DEBUG   :=
LDFLAGS_RELEASE :=

### Library names given to the linker (e.g. -l ...)
LDLIBS += -lcuds


#==============================================================================
# OPTIONS
#==============================================================================

### Verbosity ("make V=1" or "make verbose=1")
VERBOSE := $(or $(V),$(verbose))
ifeq ($(VERBOSE),)
    Q := @
else
    Q :=
endif

### Sanitizers ("make SAN=1" or "make sanitize=1")
SANITIZE := $(or $(SAN),$(sanitize))
ifeq ($(SANITIZE),1)
    CFLAGS  += $(CFLAGS_SAN)
    LDFLAGS += $(LDFLAGS_SAN)
endif


#==============================================================================
# SHELL
#==============================================================================

MKDIR   := mkdir -p
RM      := rm -f
RMDIR   := rm -rf


#==============================================================================
# BUILD MODE FLAGS APPENDS
#==============================================================================

$(DIR_BIN_DEBUG)/%:   CPPFLAGS += $(CPPFLAGS_DEBUG)
$(DIR_BIN_RELEASE)/%: CPPFLAGS += $(CPPFLAGS_RELEASE)

$(DIR_BIN_DEBUG)/%:   CFLAGS += $(CFLAGS_DEBUG)
$(DIR_BIN_RELEASE)/%: CFLAGS += $(CFLAGS_RELEASE)

$(DIR_BIN_DEBUG)/%:   LDFLAGS += $(LDFLAGS_DEBUG)
$(DIR_BIN_RELEASE)/%: LDFLAGS += $(LDFLAGS_RELEASE)


#==============================================================================
# RULES
#==============================================================================
.PHONY: all

all: debug release

#------------------------------------------------------------------------------
# Build (debug)
#------------------------------------------------------------------------------
.PHONY: debug

debug: $(TARGETS_DEBUG)

$(DIR_BIN_DEBUG)/%: $(DIR_SRC)/%.c
	@$(MKDIR) $(dir $@)
	@echo "  CC  $@"
	$(Q)$(CC) $(CPPFLAGS) $(CFLAGS) $< $(filter %.a,$^) $(LDFLAGS) $(LDLIBS) -o $@


#------------------------------------------------------------------------------
# Build (release)
#------------------------------------------------------------------------------
.PHONY: release

release: $(TARGETS_RELEASE)

$(DIR_BIN_RELEASE)/%: $(DIR_SRC)/%.c
	@$(MKDIR) $(dir $@)
	@echo "  CC  $@"
	$(Q)$(CC) $(CPPFLAGS) $(CFLAGS) $< $(filter %.a,$^) $(LDFLAGS) $(LDLIBS) -o $@


#------------------------------------------------------------------------------
# Clean generated files
#------------------------------------------------------------------------------
.PHONY: clean clean-debug clean-release distclean

clean: clean-debug clean-release

clean-debug:
	@echo "  RM  $(DIR_BIN_DEBUG)"
	$(Q)$(RMDIR) $(DIR_BIN_DEBUG)

clean-release:
	@echo "  RM  $(DIR_BIN_RELEASE)"
	$(Q)$(RMDIR) $(DIR_BIN_RELEASE)

distclean:
	@echo "  RM  $(DIR_BIN)"
	$(Q)$(RMDIR) $(DIR_BIN)


#------------------------------------------------------------------------------
# Makefile helpers
#------------------------------------------------------------------------------
.PHONY: help

help: __version
	@echo "Build targets:"
	@echo "  debug              Build examples (debug)"
	@echo "  release            Build examples (release)"
	@echo ""
	@echo "Clean targets:"
	@echo "  clean              Clean all generated files"
	@echo "  clean-debug        Clean generated files (debug)"
	@echo "  clean-release      Clean generated files (release)"
	@echo "  distclean          Clean all generated directories"
	@echo ""
	@echo "Helper targets:"
	@echo "  help               Display help"
	@echo ""
	@echo "Options:"
	@echo "  V=1, verbose=1     Enable verbose mode"
	@echo "  SAN=1, sanitize=1  Enable sanitizers"
	@echo ""
