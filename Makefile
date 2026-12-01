#==============================================================================
# Makefile for CUDS - C Utilities and Data Structures
# Author: Raphael CAUSSE
#==============================================================================

### Project info
NAME        := cuds
DESCRIPTION := C Utilities and Data Structures

### Project directories
DIR_SRC     := src
DIR_INCLUDE := include

### Project version file
VERSION_H := $(DIR_INCLUDE)/$(NAME)/version.h

### Project sources
SOURCES := \
	${DIR_SRC}/platform.c \
	${DIR_SRC}/version.c


#==============================================================================
# TOOLCHAIN
#==============================================================================

### C Compiler
CC := gcc

### C standard and warnings
CSTD := -std=c99
WARN := -Wall -Wextra -Wpedantic -Wconversion -Wshadow

### Extra flags to give to the C preprocessor (e.g. -I, -D, -U ...)
CPPFLAGS += -I$(DIR_INCLUDE)

### Build mode specific C preprocessor flags
CPPFLAGS_DEBUG   := -DDEBUG -D_CUDS_DEBUG
CPPFLAGS_RELEASE := -DNDEBUG -D_CUDS_RELEASE

### Shared library specific preprocessor flags 
CPPFLAGS_SHARED := -D_CUDS_SHARED -D_CUDS_SHARED_EXPORT

### Extra flags to give to the C compiler
CFLAGS += $(CSTD) $(WARN) -fno-omit-frame-pointer

### Build mode specific C compiler flags
CFLAGS_DEBUG   := -O1 -g3
CFLAGS_RELEASE := -O2 -g
CFLAGS_SAN     := -fsanitize=address,undefined

### Dependency flags
DEPFLAGS := -MMD -MP

### Extra flags given to the linker (e.g. -L ...)
LDFLAGS +=

### Build mode specific linker flags	
LDFLAGS_DEBUG   :=
LDFLAGS_RELEASE :=
LDFLAGS_SAN     := $(CFLAGS_SAN)

### Library names given to the linker (e.g. -l ...)
LDLIBS +=

### Archiver for static library
AR := ar

### Archiver flags
ARFLAGS := rcs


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
# REQUIRED TOOLS
#==============================================================================

### List of required tools
REQUIRED_TOOLS := awk git

### Hint message when a tool is missing (TOOL_HINT_<tool>)
TOOL_HINT_awk := the version cannot be read from the sources
TOOL_HINT_git := the revision will be "norevision"

### Function to check if a tool is missing
fn_tool_missing = $(if $(shell command -v $(1) 2>/dev/null),,$(1))

### List of missing tools
MISSING_TOOLS := $(strip $(foreach t,$(REQUIRED_TOOLS),$(call fn_tool_missing,$(t))))

### Warnings for missing tools
$(foreach t,$(MISSING_TOOLS),$(warning Required tool "$(t)" not found in PATH: $(TOOL_HINT_$(t))))


#==============================================================================
# VERSION
#==============================================================================

### Function to get a version from version file
fn_cuds_version = $(if $(filter awk,$(MISSING_TOOLS)),,$(shell awk -v macro='CUDS_VERSION_$(1)' '$$1 == "#define" && $$2 == macro { value = $$3; sub(/\r$$/, "", value); if (value ~ /^[0-9]+$$/) { print value; exit } }' "$(VERSION_H)"))

### Versions and revision
VERSION_MAJOR := $(call fn_cuds_version,MAJOR)
VERSION_MINOR := $(call fn_cuds_version,MINOR)
VERSION_PATCH := $(call fn_cuds_version,PATCH)
VERSION       := $(VERSION_MAJOR).$(VERSION_MINOR).$(VERSION_PATCH)
REVISION      := $(if $(filter git,$(MISSING_TOOLS)),norevision,$(shell git rev-parse --short HEAD 2>/dev/null || echo norevision))

### Extra flags to give to the C preprocessor
CPPFLAGS += -DCUDS_REVISION='"$(REVISION)"'


#==============================================================================
# PLATFORM
#==============================================================================

### Platform detection
CC_TARGET ?= $(shell $(CC) -dumpmachine 2>/dev/null)

ifneq ($(CC_TARGET),)
    ifneq ($(or $(findstring cygwin,$(CC_TARGET)),$(findstring msys,$(CC_TARGET)),$(findstring mingw,$(CC_TARGET)),$(findstring windows,$(CC_TARGET))),)
        # x86_64-pc-cygwin
        ifneq ($(findstring cygwin,$(CC_TARGET)),)
            PLATFORM := cygwin
            FAMILY   := posix
        # x86_64-pc-msys
        else ifneq ($(findstring msys,$(CC_TARGET)),)
            PLATFORM := msys
            FAMILY   := posix
        # x86_64-w64-mingw32 (ucrt64), x86_64-w64-windows-gnu (clang64)
        else
            PLATFORM := windows
            FAMILY   := win32
        endif
    # arm64-apple-darwin
    else ifneq ($(findstring apple,$(CC_TARGET)),)
        PLATFORM := macos
        FAMILY   := posix
    # x86_64-linux-gnu
    else ifneq ($(findstring linux,$(CC_TARGET)),)
        PLATFORM := linux
        FAMILY   := posix
    # any other known target
    else
        PLATFORM := unix
        FAMILY   := posix
    endif
else
    UNAME_S := $(shell uname -s 2>/dev/null)
    ifeq ($(OS),Windows_NT)
        ifneq ($(filter CYGWIN%,$(UNAME_S)),)
            PLATFORM := cygwin
            FAMILY   := posix
        else ifneq ($(filter MSYS%,$(UNAME_S)),)
            PLATFORM := msys
            FAMILY   := posix
        else
            PLATFORM := windows
            FAMILY   := win32
        endif
    else ifeq ($(UNAME_S),Darwin)
        PLATFORM := macos
        FAMILY   := posix
    else ifeq ($(UNAME_S),Linux)
        PLATFORM := linux
        FAMILY   := posix
    else
        PLATFORM := unix
        FAMILY   := posix
    endif
endif

ifneq ($(filter windows cygwin msys,$(PLATFORM)),)
    EXE_EXT := .exe
else
    EXE_EXT :=
endif

### Platform specifics
CPPFLAGS_PLAT   :=
CFLAGS_SHARED   := -fPIC -fvisibility=hidden
INSTALL_LINKS   := :
SHARED_POSTLINK := :

ifeq ($(PLATFORM),linux)
    CPPFLAGS_PLAT   := -D_DEFAULT_SOURCE
    SONAME          := lib$(NAME).so.$(VERSION_MAJOR)
    SHARED_NAME     := lib$(NAME).so.$(VERSION)
    LDFLAGS_SHARED  := -shared -Wl,-soname,$(SONAME)
    INSTALL_LINKS   := cd $(DESTDIR)$(LIBDIR) && ln -sf $(SHARED_NAME) $(SONAME) && ln -sf $(SONAME) lib$(NAME).so
    SHARED_POSTLINK  = ln -sf $(SHARED_NAME) $(@D)/$(SONAME) && ln -sf $(SONAME) $(@D)/lib$(NAME).so
else ifeq ($(PLATFORM),windows)
    CFLAGS_SHARED   :=
    SHARED_NAME     := $(NAME).dll
    LDFLAGS_SHARED   = -shared -Wl,--out-implib,$(@D)/lib$(NAME).dll.a
else ifeq ($(PLATFORM),cygwin)
    CFLAGS_SHARED   :=
    SHARED_NAME     := cyg$(NAME)-$(VERSION_MAJOR).dll
    LDFLAGS_SHARED   = -shared -Wl,--out-implib,$(@D)/lib$(NAME).dll.a
else ifeq ($(PLATFORM),msys)
    CFLAGS_SHARED   :=
    SHARED_NAME     := msys-$(NAME)-$(VERSION_MAJOR).dll
    LDFLAGS_SHARED   = -shared -Wl,--out-implib,$(@D)/lib$(NAME).dll.a
else ifeq ($(PLATFORM),macos)
    SHARED_NAME     := lib$(NAME).dylib
    LDFLAGS_SHARED  := -dynamiclib -install_name $(LIBDIR)/$(SHARED_NAME)
else
    CPPFLAGS_PLAT   := -D_DEFAULT_SOURCE
    SHARED_NAME     := lib$(NAME).so
    LDFLAGS_SHARED  := -shared
endif

### Extra flags to give to the C preprocessor
CPPFLAGS += $(CPPFLAGS_PLAT)


#==============================================================================
# DIRECTORIES AND FILES
#==============================================================================

### Install directories
PREFIX       ?= /usr/local
DESTDIR      ?=
BINDIR       ?= $(PREFIX)/bin
LIBDIR       ?= $(PREFIX)/lib
INCLUDEDIR   ?= $(PREFIX)/include
PKGCONFIGDIR ?= $(LIBDIR)/pkgconfig

### Generation directories
DIR_BUILD         := build
DIR_LIB           := lib
DIR_BUILD_DEBUG   := $(DIR_BUILD)/debug
DIR_BUILD_RELEASE := $(DIR_BUILD)/release
DIR_LIB_DEBUG     := $(DIR_LIB)/debug
DIR_LIB_RELEASE   := $(DIR_LIB)/release

### Object files
OBJ_STATIC_DEBUG   := $(patsubst $(DIR_SRC)/%.c,$(DIR_BUILD_DEBUG)/static/%.o,$(SOURCES))
OBJ_SHARED_DEBUG   := $(patsubst $(DIR_SRC)/%.c,$(DIR_BUILD_DEBUG)/shared/%.o,$(SOURCES))
OBJ_STATIC_RELEASE := $(patsubst $(DIR_SRC)/%.c,$(DIR_BUILD_RELEASE)/static/%.o,$(SOURCES))
OBJ_SHARED_RELEASE := $(patsubst $(DIR_SRC)/%.c,$(DIR_BUILD_RELEASE)/shared/%.o,$(SOURCES))

### Dependency files
DEPENDENCIES := \
	$(OBJ_STATIC_DEBUG:.o=.d)   \
	$(OBJ_SHARED_DEBUG:.o=.d)   \
	$(OBJ_STATIC_RELEASE:.o=.d) \
	$(OBJ_SHARED_RELEASE:.o=.d)

### Libraries
LIB_STATIC_DEBUG   := $(DIR_LIB_DEBUG)/lib$(NAME).a
LIB_SHARED_DEBUG   := $(DIR_LIB_DEBUG)/$(SHARED_NAME)
LIB_STATIC_RELEASE := $(DIR_LIB_RELEASE)/lib$(NAME).a
LIB_SHARED_RELEASE := $(DIR_LIB_RELEASE)/$(SHARED_NAME)


#==============================================================================
# SHELL
#==============================================================================

MKDIR   := mkdir -p
RM      := rm -f
RMDIR   := rm -rf
INSTALL := install


#==============================================================================
# BUILD MODE FLAGS APPENDS
#==============================================================================

$(DIR_BUILD_DEBUG)/%:   CPPFLAGS += $(CPPFLAGS_DEBUG)
$(DIR_BUILD_RELEASE)/%: CPPFLAGS += $(CPPFLAGS_RELEASE)

$(DIR_BUILD_DEBUG)/%:   CFLAGS += $(CFLAGS_DEBUG)
$(DIR_BUILD_RELEASE)/%: CFLAGS += $(CFLAGS_RELEASE)

$(DIR_LIB_DEBUG)/%:   LDFLAGS += $(LDFLAGS_DEBUG)
$(DIR_LIB_RELEASE)/%: LDFLAGS += $(LDFLAGS_RELEASE)


#==============================================================================
# RECIPES
#==============================================================================

define RECIPE_CC_STATIC
	@$(MKDIR) $(dir $@)
	@echo "  CC  $@"
	$(Q)$(CC) $(CPPFLAGS) $(CFLAGS) $(DEPFLAGS) -c $< -o $@
endef

define RECIPE_CC_SHARED
	@$(MKDIR) $(dir $@)
	@echo "  CC  $@"
	$(Q)$(CC) $(CPPFLAGS) $(CPPFLAGS_SHARED) $(CFLAGS) $(CFLAGS_SHARED) $(DEPFLAGS) -c $< -o $@
endef

define RECIPE_AR
	@$(MKDIR) $(dir $@)
	@$(RM) $@
	@echo "  AR  $@"
	$(Q)$(AR) $(ARFLAGS) $@ $^
endef

define RECIPE_LD_SHARED
	@$(MKDIR) $(dir $@)
	@echo "  LD  $@"
	$(Q)$(CC) $(LDFLAGS) $(LDFLAGS_SHARED) -o $@ $^ $(LDLIBS)
	$(Q)$(SHARED_POSTLINK)
endef


#==============================================================================
# RULES
#==============================================================================
.PHONY: all

all: debug release

### Internal rules protection
$(if $(filter __%,$(MAKECMDGOALS)),$(error Rules prefixed with "__" are only for internal use))


#------------------------------------------------------------------------------
# (Internal) Check configuration
#------------------------------------------------------------------------------
.PHONY: __check_conf

### Source files check (listed but missing files)
MISSING_SOURCES := $(filter-out $(wildcard $(SOURCES)),$(SOURCES))

__check_conf:
ifeq ($(and $(VERSION_MAJOR),$(VERSION_MINOR),$(VERSION_PATCH)),)
	$(error Cannot read the version from $(VERSION_H))
endif
ifeq ($(SOURCES),)
	$(error No source file(s) declared in SOURCES)
endif
ifneq ($(MISSING_SOURCES),)
	$(error Missing source file(s): $(MISSING_SOURCES))
endif
ifneq ($(VERBOSE),)
	$(info Platform $(PLATFORM))
endif


#------------------------------------------------------------------------------
# Build (debug)
#------------------------------------------------------------------------------
.PHONY: debug debug-static debug-shared

debug: debug-static debug-shared

debug-static: __check_conf $(LIB_STATIC_DEBUG)

debug-shared: __check_conf $(LIB_SHARED_DEBUG)


#------------------------------------------------------------------------------
# Build (release)
#------------------------------------------------------------------------------
.PHONY: release release-static release-shared

release: release-static release-shared

release-static: __check_conf $(LIB_STATIC_RELEASE)

release-shared: __check_conf $(LIB_SHARED_RELEASE)


#------------------------------------------------------------------------------
# Archive / link libraries
#------------------------------------------------------------------------------

$(LIB_STATIC_DEBUG): $(OBJ_STATIC_DEBUG)
	$(RECIPE_AR)

$(LIB_STATIC_RELEASE): $(OBJ_STATIC_RELEASE)
	$(RECIPE_AR)

$(LIB_SHARED_DEBUG): $(OBJ_SHARED_DEBUG)
	$(RECIPE_LD_SHARED)

$(LIB_SHARED_RELEASE): $(OBJ_SHARED_RELEASE)
	$(RECIPE_LD_SHARED)


#------------------------------------------------------------------------------
# Compile C source files
#------------------------------------------------------------------------------

$(DIR_BUILD_DEBUG)/static/%.o: $(DIR_SRC)/%.c
	$(RECIPE_CC_STATIC)

$(DIR_BUILD_DEBUG)/shared/%.o: $(DIR_SRC)/%.c
	$(RECIPE_CC_SHARED)

$(DIR_BUILD_RELEASE)/static/%.o: $(DIR_SRC)/%.c
	$(RECIPE_CC_STATIC)

$(DIR_BUILD_RELEASE)/shared/%.o: $(DIR_SRC)/%.c
	$(RECIPE_CC_SHARED)


#------------------------------------------------------------------------------
# (Internal) Installation
#------------------------------------------------------------------------------
.PHONY: __install_headers __install_static __install_shared __install_pkgconfig

### Permissions
PERM_RW__R := 644
PERM_RWX_R := 755

### Commands
INSTALL_DIR := $(INSTALL) -d
INSTALL_FILE := $(INSTALL) -m $(PERM_RW__R)
INSTALL_EXEC := $(INSTALL) -m $(PERM_RWX_R)

__install_headers:
	$(Q)$(INSTALL_DIR) $(DESTDIR)$(INCLUDEDIR)/$(NAME)
	@echo "  INSTALL  $(NAME) public headers in $(DESTDIR)$(INCLUDEDIR)/$(NAME)/"
	$(Q)$(INSTALL_FILE) $(DIR_INCLUDE)/$(NAME)/*.h $(DESTDIR)$(INCLUDEDIR)/$(NAME)/

__install_static: release-static
	$(Q)$(INSTALL_DIR) $(DESTDIR)$(LIBDIR)
	@echo "  INSTALL  $(NAME) static library in $(DESTDIR)$(LIBDIR)/"
	$(Q)$(INSTALL_FILE) $(LIB_STATIC_RELEASE) $(DESTDIR)$(LIBDIR)/

ifeq ($(PLATFORM),windows)
__install_shared: release-shared
	$(Q)$(INSTALL_DIR) $(DESTDIR)$(BINDIR) $(DESTDIR)$(LIBDIR)
	@echo "  INSTALL  $(NAME) shared library in $(DESTDIR)$(BINDIR)/"
	$(Q)$(INSTALL_EXEC) $(LIB_SHARED_RELEASE) $(DESTDIR)$(BINDIR)/
	@echo "  INSTALL  $(NAME) shared library in $(DESTDIR)$(LIBDIR)/"
	$(Q)$(INSTALL_FILE) $(DIR_LIB_RELEASE)/lib$(NAME).dll.a $(DESTDIR)$(LIBDIR)/
else
__install_shared: release-shared
	$(Q)$(INSTALL_DIR) $(DESTDIR)$(LIBDIR)
	@echo "  INSTALL  $(NAME) shared library in $(DESTDIR)$(LIBDIR)/"
	$(Q)$(INSTALL_EXEC) $(LIB_SHARED_RELEASE) $(DESTDIR)$(LIBDIR)/
	@echo "  INSTALL  $(NAME) shared library symlinks"
	$(Q)$(INSTALL_LINKS)
endif

__install_pkgconfig:
	$(Q)$(INSTALL_DIR) $(DESTDIR)$(PKGCONFIGDIR)
	@echo "  INSTALL  $(NAME) pkgconfig file in $(DESTDIR)$(PKGCONFIGDIR)/"
	$(Q)printf '%s\n' \
		'prefix=$(PREFIX)' \
		'libdir=$(LIBDIR)' \
		'includedir=$(INCLUDEDIR)' \
		'' \
		'Name: $(NAME)' \
		'Description: $(DESCRIPTION)' \
		'Version: $(VERSION)' \
		'Libs: -L$${libdir} -l$(NAME)' \
		'Cflags: -I$${includedir}' \
		> $(DESTDIR)$(PKGCONFIGDIR)/$(NAME).pc.tmp
	$(Q)$(INSTALL_FILE) $(DESTDIR)$(PKGCONFIGDIR)/$(NAME).pc.tmp $(DESTDIR)$(PKGCONFIGDIR)/$(NAME).pc
	$(Q)$(RM) $(DESTDIR)$(PKGCONFIGDIR)/$(NAME).pc.tmp


#------------------------------------------------------------------------------
# Installation
#------------------------------------------------------------------------------
.PHONY: install uninstall

install: release __install_headers __install_static __install_shared __install_pkgconfig

uninstall:
	@echo "  RM  $(NAME) public headers in $(DESTDIR)$(INCLUDEDIR)/"
	@$(RMDIR) $(DESTDIR)$(INCLUDEDIR)/$(NAME)
	@echo "  RM  $(NAME) static library in $(DESTDIR)$(LIBDIR)"
	@$(RM) $(DESTDIR)$(LIBDIR)/lib$(NAME).a $(DESTDIR)$(LIBDIR)/lib$(NAME).dll.a
	@echo "  RM  $(NAME) shared library in $(DESTDIR)$(LIBDIR)"
	@$(RM) $(DESTDIR)$(LIBDIR)/lib$(NAME).so* $(DESTDIR)$(LIBDIR)/lib$(NAME).dylib 
	@echo "  RM  $(NAME) shared library in $(DESTDIR)$(BINDIR)"
	@$(RM) $(DESTDIR)$(BINDIR)/$(NAME).dll
	@echo "  RM  $(NAME) pkgconfig file in $(DESTDIR)$(PKGCONFIGDIR)"
	@$(RM) $(DESTDIR)$(PKGCONFIGDIR)/$(NAME).pc


#------------------------------------------------------------------------------
# Clean generated files
#------------------------------------------------------------------------------
.PHONY: clean clean-debug clean-release distclean

clean: clean-debug clean-release

clean-debug:
	@echo "  RM  $(DIR_BUILD_DEBUG)"
	$(Q)$(RMDIR) $(DIR_BUILD_DEBUG)
	@echo "  RM  $(DIR_LIB_DEBUG)"
	$(Q)$(RMDIR) $(DIR_LIB_DEBUG)

clean-release:
	@echo "  RM  $(DIR_BUILD_RELEASE)"
	$(Q)$(RMDIR) $(DIR_BUILD_RELEASE)
	@echo "  RM  $(DIR_LIB_RELEASE)"
	$(Q)$(RMDIR) $(DIR_LIB_RELEASE)

distclean:
	@echo "  RM  $(DIR_BUILD)"
	$(Q)$(RMDIR) $(DIR_BUILD)
	@echo "  RM  $(DIR_LIB)"
	$(Q)$(RMDIR) $(DIR_LIB)


#------------------------------------------------------------------------------
# (Internal) Project version
#------------------------------------------------------------------------------
.PHONY: __version

__version:
	@echo "$(NAME) $(VERSION) ($(REVISION))"
	@echo "Built for $(PLATFORM) ($(FAMILY) $(CC_TARGET))"
	@echo ""


#------------------------------------------------------------------------------
# Makefile helpers
#------------------------------------------------------------------------------
.PHONY: info version help

info: __version
	@echo "Informations:"
	@echo "  CC                $(CC)"
	@echo "  CPPFLAGS          $(CPPFLAGS)"
	@echo "  CPPFLAGS_DEBUG    $(CPPFLAGS_DEBUG)"
	@echo "  CPPFLAGS_RELEASE  $(CPPFLAGS_RELEASE)"
	@echo "  CPPFLAGS_SHARED   $(CPPFLAGS_SHARED)"
	@echo "  CFLAGS            $(CFLAGS)"
	@echo "  CFLAGS_DEBUG      $(CFLAGS_DEBUG)"
	@echo "  CFLAGS_RELEASE    $(CFLAGS_RELEASE)"
	@echo "  CFLAGS_SHARED     $(CFLAGS_SHARED)"
	@echo "  CFLAGS_SAN        $(CFLAGS_SAN)"
	@echo "  DEPFLAGS          $(DEPFLAGS)"
	@echo "  LDFLAGS           $(LDFLAGS)"
	@echo "  LDFLAGS_DEBUG     $(LDFLAGS_DEBUG)"
	@echo "  LDFLAGS_RELEASE   $(LDFLAGS_RELEASE)"
	@echo "  LDFLAGS_SHARED    $(LDFLAGS_SHARED)"
	@echo "  LDFLAGS_SAN       $(LDFLAGS_SAN)"
	@echo "  LDLIBS            $(LDLIBS)"
	@echo "  AR                $(AR)"
	@echo "  ARFLAGS           $(ARFLAGS)"
	@echo ""

version: __version
	@echo "===== MAKE ================================================="
	@which $(MAKE)
	@$(MAKE) --version
	@echo ""
	@echo "===== CC ==================================================="
	@which $(CC)
	@$(CC) --version
	@echo ""
	@echo "===== AR ==================================================="
	@which $(AR)
	@$(AR) --version
	@echo ""

help: __version
	@echo "Build targets:"
	@echo "  debug              Build static + shared libraries (debug)"
	@echo "  debug-static       Build only the static library (debug)"
	@echo "  debug-shared       Build only the shared library (debug)"
	@echo "  release            Build static + shared libraries (release)"
	@echo "  release-static     Build only the static library (release)"
	@echo "  release-shared     Build only the shared library (release)"
	@echo ""
	@echo "Install targets:"
	@echo "  install            Install libraries"
	@echo "  uninstall          Uninstall libraries"
	@echo ""
	@echo "Clean targets:"
	@echo "  clean              Clean all generated files"
	@echo "  clean-debug        Clean generated files (debug)"
	@echo "  clean-release      Clean generated files (release)"
	@echo "  distclean          Clean all generated directories"
	@echo ""
	@echo "Helper targets:"
	@echo "  help               Display help"
	@echo "  version            Display versions"
	@echo "  info               Display project informations"
	@echo ""
	@echo "Options:"
	@echo "  V=1, verbose=1     Enable verbose mode"
	@echo "  SAN=1, sanitize=1  Enable sanitizers"
	@echo ""


#------------------------------------------------------------------------------
# Load dependency files
#------------------------------------------------------------------------------

-include $(DEPENDENCIES)
