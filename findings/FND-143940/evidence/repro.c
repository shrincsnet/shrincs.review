#include <stdio.h>
#include <string.h>
#include <assert.h>
#include <sys/wait.h>
#include <unistd.h>

#define ENABLE_MODULE_EXTRAKEYS 1
#define ENABLE_MODULE_SILENTPAYMENTS 1
#include "secp521r1.c"

static int g_illegal_calls = 0;
static char g_illegal_msg[128] = {0};

static void custom_illegal_cb(const char *msg, void *data) {
    (void)data;
    g_illegal_calls++;
    strncpy(g_illegal_msg, msg, sizeof(g_illegal_msg) - 1);
}

int main(void) {
    secp521r1_context *ctx = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    unsigned char scan_sk[66], spend_sk[66], label_tweak[66];
    secp521r1_pubkey spend_pk, labeled_distinct, spend_pk_inplace;
    secp521r1_silentpayments_label label;

    memset(scan_sk, 0, 66); scan_sk[65] = 3;
    memset(spend_sk, 0, 66); spend_sk[65] = 5;

    assert(secp521r1_ec_pubkey_create(ctx, &spend_pk, spend_sk));
    assert(secp521r1_silentpayments_recipient_label_create(ctx, &label, label_tweak, scan_sk, 1));

    /* 1. Distinct buffers: succeeds */
    int r1 = secp521r1_silentpayments_recipient_create_labeled_spend_pubkey(ctx, &labeled_distinct, &spend_pk, &label);
    printf("distinct_buffers: ret=%d\n", r1);

    /* 2. Aliased with custom non-aborting illegal callback: fires ARG_CHECK(0), zeroes input, returns 0 */
    secp521r1_context *ctx_cb = secp521r1_context_create(SECP521R1_CONTEXT_NONE);
    secp521r1_context_set_illegal_callback(ctx_cb, custom_illegal_cb, NULL);
    spend_pk_inplace = spend_pk;
    int r2 = secp521r1_silentpayments_recipient_create_labeled_spend_pubkey(ctx_cb, &spend_pk_inplace, &spend_pk_inplace, &label);
    int all_zero = 1;
    for (size_t i = 0; i < sizeof(spend_pk_inplace.data); i++) {
        if (spend_pk_inplace.data[i] != 0) { all_zero = 0; break; }
    }
    printf("aliased_custom_cb: ret=%d illegal_calls=%d msg=\"%s\" input_zeroed=%d\n",
           r2, g_illegal_calls, g_illegal_msg, all_zero);

    /* 3. Aliased with default context: aborts via SIGABRT */
    fflush(stdout);
    pid_t pid = fork();
    if (pid == 0) {
        spend_pk_inplace = spend_pk;
        (void)secp521r1_silentpayments_recipient_create_labeled_spend_pubkey(ctx, &spend_pk_inplace, &spend_pk_inplace, &label);
        _exit(0);
    }
    int status = 0;
    waitpid(pid, &status, 0);
    printf("aliased_default_ctx: signaled=%d sig=%d (SIGABRT=%d)\n",
           WIFSIGNALED(status) ? 1 : 0, WIFSIGNALED(status) ? WTERMSIG(status) : 0, SIGABRT);

    secp521r1_context_destroy(ctx_cb);
    secp521r1_context_destroy(ctx);
    return 0;
}
