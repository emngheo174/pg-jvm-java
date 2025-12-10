#include "postgres.h"
#include "fmgr.h"
#include "miscadmin.h"
#include <jni.h>

PG_MODULE_MAGIC;

static JavaVM *g_jvm = NULL;
static JNIEnv *g_env = NULL;

void _PG_init(void)
{
    JavaVMInitArgs vm_args;
    JavaVMOption options[1];
    jint rc;

    options[0].optionString = "-Djava.class.path=/app/java/app.jar";

    vm_args.version = JNI_VERSION_1_8;
    vm_args.nOptions = 1;
    vm_args.options = options;
    vm_args.ignoreUnrecognized = JNI_FALSE;

    rc = JNI_CreateJavaVM(&g_jvm, (void **)&g_env, &vm_args);
    if (rc != 0 || g_env == NULL) {
        elog(ERROR, "Could not create Java VM (rc=%d)", rc);
        return;
    }

    elog(LOG, "JVM created from extension; calling Server.main()");

    jclass cls = (*g_env)->FindClass(g_env, "com/example/server/Server");
    if (cls == NULL) {
        elog(ERROR, "Could not find Server class");
        return;
    }

    jmethodID mid = (*g_env)->GetStaticMethodID(g_env, cls, "main", "([Ljava/lang/String;)V");
    if (mid == NULL) {
        elog(ERROR, "Could not find Server.main");
        return;
    }

    jclass strCls = (*g_env)->FindClass(g_env, "java/lang/String");
    jobjectArray args = (*g_env)->NewObjectArray(g_env, 0, strCls, NULL);

    (*g_env)->CallStaticVoidMethod(g_env, cls, mid, args);

    elog(LOG, "Called Server.main() successfully.");
}
