EXTENSION = jvm_http
MODULES = jvm_http
DATA = jvm_http--1.0.sql
PG_CONFIG = pg_config

# Detect OS for JNI paths
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
    JAVA_HOME ?= $(shell /usr/libexec/java_home 2>/dev/null)
    JNI_PLATFORM = darwin
else
    JAVA_HOME ?= /usr/lib/jvm/temurin-17-jdk
    JNI_PLATFORM = linux
endif

JVM_LIB_PATH = $(JAVA_HOME)/lib/server

PG_CPPFLAGS = -I$(JAVA_HOME)/include -I$(JAVA_HOME)/include/$(JNI_PLATFORM)
PG_LDFLAGS = -L$(JVM_LIB_PATH) -Wl,-rpath,$(JVM_LIB_PATH) -ljvm

PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)
