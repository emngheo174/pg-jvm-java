EXTENSION = jvm_http
MODULES = jvm_http
DATA = jvm_http--1.0.sql
PG_CONFIG = pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)

JAVA_HOME ?= /usr/lib/jvm/temurin-17-jdk
PG_CPPFLAGS += -I$(JAVA_HOME)/include -I$(JAVA_HOME)/include/linux
SHLIB_LINK += -L$(JAVA_HOME)/lib/server -ljvm
