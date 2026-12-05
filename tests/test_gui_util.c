/* Tests for the GTK-free GUI helpers: gui/jsonutil.c and gui/keymap.c. */
#include <stdio.h>
#include <string.h>

#include "../gui/jsonutil.h"
#include "../gui/keymap.h"

static int failures;
#define CHECK(cond) do { if (!(cond)) { printf("FAIL %s:%d  %s\n", __FILE__, __LINE__, #cond); failures++; } } while (0)

static void roundtrip(const char *value)
{
    GString *o = g_string_new("{");
    json_put_string(o, "name", value);
    char back[128];
    CHECK(json_get_string(o->str, "name", back, sizeof(back)));
    CHECK(strcmp(back, value) == 0);
    g_string_free(o, TRUE);
}

static void test_json(void)
{
    roundtrip("plain");
    roundtrip("");
    roundtrip("Jogo r\xC3\xA1pido \xE2\x80\x94 a\xC3\xA7\xC3\xA3o");
    roundtrip("quote \" back\\slash\nline\ttab\rcr\x01" "1");

    char s[64];
    /* files written by earlier versions escaped UTF-8 as octal */
    CHECK(json_get_string("{\"name\": \"r\\303\\241pido\"}", "name", s, sizeof(s)));
    CHECK(strcmp(s, "r\xC3\xA1pido") == 0);
    /* truncation never leaves half a character */
    char tiny[3];
    CHECK(json_get_string("{\"name\": \"a\xC3\xA1\"}", "name", tiny, sizeof(tiny)));
    CHECK(strcmp(tiny, "a") == 0);
    CHECK(!json_get_string("{\"name\": 3}", "name", s, sizeof(s)));

    int v[4] = {0};
    CHECK(json_get_int_array("{\"a\": [1,-2, 3]}", "a", v, 4) == 3 && v[1] == -2 && v[2] == 3);
    CHECK(json_get_int_array("{\"a\": [1,2,3]}", "a", v, 2) == 2);
    CHECK(json_get_int_array("{\"a\": [x]}", "a", v, 4) == 0);
    CHECK(json_get_int("{\"n\": 42}", "n", 7) == 42);
    CHECK(json_get_int("{\"n\": }", "n", 7) == 7);
    CHECK(json_get_int("{}", "n", 7) == 7);
}

static void test_keymap(void)
{
    CHECK(keymap_hid_from_gdk(30 + 8) == 0x04); /* A */
    CHECK(keymap_hid_from_gdk(0) == 0 && keymap_hid_from_gdk(5000) == 0);
    CHECK(keymap_modifier_bit(29 + 8) == 0x01 && keymap_modifier_bit(30 + 8) == 0);

    char n[64];
    keymap_name(0x03, 0x04, n, sizeof(n));
    CHECK(strcmp(n, "Ctrl + Shift + A") == 0);
    keymap_key_name(0x27, n, sizeof(n));
    CHECK(strcmp(n, "0") == 0);
    keymap_key_name(0x45, n, sizeof(n));
    CHECK(strcmp(n, "F12") == 0);
    keymap_key_name(0x62, n, sizeof(n));
    CHECK(strcmp(n, "Num 0") == 0);
    char small[5];
    keymap_name(0x0f, 0x04, small, sizeof(small));
    CHECK(strcmp(small, "Ctrl") == 0);
}

int main(void)
{
    test_json();
    test_keymap();
    if (failures) {
        printf("%d check(s) failed\n", failures);
        return 1;
    }
    printf("gui helpers: all checks passed\n");
    return 0;
}
