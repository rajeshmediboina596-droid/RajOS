#include <linux/init.h>
#include <linux/module.h>

static int __init rajos_hello_init(void)
{
    pr_info("rajos_hello: loaded\n");
    return 0;
}

static void __exit rajos_hello_exit(void)
{
    pr_info("rajos_hello: unloaded\n");
}

module_init(rajos_hello_init);
module_exit(rajos_hello_exit);

MODULE_AUTHOR("RAJOS");
MODULE_DESCRIPTION("RAJOS Phase 5 hello module");
MODULE_LICENSE("GPL");
