/* Sanity checks for the device table: catches a typo in a new device header. */
#include <stdio.h>
#include <string.h>

#include "../devices/registry.h"
#include "../devices/device.h"

static int failures;
#define CHECK(cond) do { if (!(cond)) { printf("FAIL %s:%d  %s\n", __FILE__, __LINE__, #cond); failures++; } } while (0)

int main(void)
{
    CHECK(ajazz_lookup_name(0x249A, 0x5C2F) != NULL);
    CHECK(ajazz_lookup_name(0x1234, 0x5678) == NULL);
    CHECK(strcmp(ajazz_lookup_mode(0x249A, 0x5C2F), "2.4G") == 0);
    CHECK(strcmp(ajazz_lookup_mode(0x248A, 0x5C2E), "USB") == 0);
    CHECK(ajazz_lookup_mode(0, 0) == NULL);

    CHECK(strcmp(ajazz_lookup_name_by_devid("N625"), "AJ179 V2 MAX") == 0);
    CHECK(ajazz_lookup_name_by_devid("????") == NULL);
    CHECK(ajazz_lookup_confirmed_caps("N625") & AJAZZ_CAP_MACRO);
    CHECK(ajazz_lookup_confirmed_caps("M620") == 0);

    CHECK(strcmp(ajazz_lookup_image("AJ179 V2 MAX"), "aj179") == 0);
    CHECK(strcmp(ajazz_lookup_image("AJ159"), "aj159") == 0);
    CHECK(strcmp(ajazz_lookup_image("T500"), "generic") == 0);
    CHECK(strcmp(ajazz_lookup_image(NULL), "generic") == 0);

    if (failures) {
        printf("%d check(s) failed\n", failures);
        return 1;
    }
    printf("registry: all checks passed\n");
    return 0;
}
