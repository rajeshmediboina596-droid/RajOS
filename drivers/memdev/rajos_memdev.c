#include <linux/cdev.h>
#include <linux/device.h>
#include <linux/fs.h>
#include <linux/init.h>
#include <linux/module.h>
#include <linux/mutex.h>
#include <linux/uaccess.h>
#include <linux/string.h>

#include "rajos_memdev.h"

struct rajos_memdev {
    struct cdev cdev;
    struct mutex lock;
    char data[RAJOS_MEMDEV_BUFFER_SIZE];
    size_t length;
};

static struct rajos_memdev memdev;
static dev_t dev_number;
static struct class *rajos_class;

static int rajos_memdev_open(struct inode *inode, struct file *file)
{
    file->private_data = container_of(inode->i_cdev, struct rajos_memdev, cdev);
    return 0;
}

static ssize_t rajos_memdev_read(struct file *file, char __user *user_buffer,
                                 size_t count, loff_t *offset)
{
    struct rajos_memdev *device = file->private_data;
    size_t position;
    size_t copy_count;
    ssize_t ret;

    if (*offset < 0)
        return -EINVAL;
    if (count == 0)
        return 0;
    if (mutex_lock_interruptible(&device->lock))
        return -ERESTARTSYS;

    position = (size_t)*offset;
    if (position >= device->length) {
        ret = 0;
        goto out;
    }

    copy_count = min_t(size_t, count, device->length - position);
    if (copy_to_user(user_buffer, device->data + position, copy_count)) {
        ret = -EFAULT;
        goto out;
    }

    *offset += copy_count;
    ret = copy_count;

out:
    mutex_unlock(&device->lock);
    return ret;
}

static ssize_t rajos_memdev_write(struct file *file,
                                  const char __user *user_buffer, size_t count,
                                  loff_t *offset)
{
    struct rajos_memdev *device = file->private_data;
    char temporary[RAJOS_MEMDEV_BUFFER_SIZE];
    size_t position;
    size_t copy_count;
    ssize_t ret;

    if (*offset < 0)
        return -EINVAL;
    if (count == 0)
        return 0;
    if (mutex_lock_interruptible(&device->lock))
        return -ERESTARTSYS;

    position = (size_t)*offset;
    if (position > device->length) {
        ret = -EINVAL;
        goto out;
    }
    if (position >= RAJOS_MEMDEV_BUFFER_SIZE) {
        ret = -ENOSPC;
        goto out;
    }

    copy_count = min_t(size_t, count, RAJOS_MEMDEV_BUFFER_SIZE - position);
    if (copy_from_user(temporary, user_buffer, copy_count)) {
        ret = -EFAULT;
        goto out;
    }

    memcpy(device->data + position, temporary, copy_count);
    *offset += copy_count;
    if ((size_t)*offset > device->length)
        device->length = (size_t)*offset;
    ret = copy_count;

out:
    mutex_unlock(&device->lock);
    return ret;
}

static int rajos_memdev_release(struct inode *inode, struct file *file)
{
    return 0;
}

static const struct file_operations rajos_memdev_fops = {
    .owner = THIS_MODULE,
    .open = rajos_memdev_open,
    .read = rajos_memdev_read,
    .write = rajos_memdev_write,
    .release = rajos_memdev_release,
    .llseek = default_llseek,
};

static int __init rajos_memdev_init(void)
{
    struct device *device;
    int ret;

    mutex_init(&memdev.lock);

    ret = alloc_chrdev_region(&dev_number, 0, 1, RAJOS_MEMDEV_NAME);
    if (ret) {
        pr_err("%s: failed to allocate a device number: %d\n",
               RAJOS_MEMDEV_NAME, ret);
        return ret;
    }

    cdev_init(&memdev.cdev, &rajos_memdev_fops);
    memdev.cdev.owner = THIS_MODULE;
    ret = cdev_add(&memdev.cdev, dev_number, 1);
    if (ret) {
        pr_err("%s: failed to add the character device: %d\n",
               RAJOS_MEMDEV_NAME, ret);
        goto err_unregister;
    }

    rajos_class = class_create(RAJOS_MEMDEV_NAME);
    if (IS_ERR(rajos_class)) {
        ret = PTR_ERR(rajos_class);
        pr_err("%s: failed to create the device class: %d\n",
               RAJOS_MEMDEV_NAME, ret);
        goto err_cdev;
    }

    device = device_create(rajos_class, NULL, dev_number, NULL,
                           RAJOS_MEMDEV_NAME);
    if (IS_ERR(device)) {
        ret = PTR_ERR(device);
        pr_err("%s: failed to create the device node: %d\n",
               RAJOS_MEMDEV_NAME, ret);
        goto err_class;
    }

    pr_info("%s: registered major=%u minor=%u\n", RAJOS_MEMDEV_NAME,
            MAJOR(dev_number), MINOR(dev_number));
    return 0;

err_class:
    class_destroy(rajos_class);
err_cdev:
    cdev_del(&memdev.cdev);
err_unregister:
    unregister_chrdev_region(dev_number, 1);
    return ret;
}

static void __exit rajos_memdev_exit(void)
{
    device_destroy(rajos_class, dev_number);
    class_destroy(rajos_class);
    cdev_del(&memdev.cdev);
    unregister_chrdev_region(dev_number, 1);
    pr_info("%s: unregistered\n", RAJOS_MEMDEV_NAME);
}

module_init(rajos_memdev_init);
module_exit(rajos_memdev_exit);

MODULE_AUTHOR("RAJOS");
MODULE_DESCRIPTION("RAJOS bounded in-memory character device");
MODULE_LICENSE("GPL");
