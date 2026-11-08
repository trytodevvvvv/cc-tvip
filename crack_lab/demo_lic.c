/* demo_lic.c - target binary for the crack lab (license check archetype).
 *
 * Build:
 *   zig cc -target x86_64-windows-gnu -O1 -o demo_lic.exe demo_lic.c
 *
 * Behaviour:
 *   no %APPDATA%\.demo\license.key   -> TRIAL MODE, exit 1
 *   bad format / bad checksum        -> TRIAL MODE, exit 1
 *   good key                         -> LICENSED, exit 0
 *
 * This is the most common native license-check shape:
 *   main -> check_license -> validate_serial
 * with all three returning bool in al/eax.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned int serial_sum(const char *s)
{
    unsigned int h = 5381u;
    while (*s)
        h = ((h << 5) + h) ^ (unsigned char)*s++;
    return h;
}

int validate_serial(const char *s)
{
    int i;

    if (strlen(s) != 19)
        return 0;

    for (i = 0; i < 19; i++) {
        if (i % 5 == 4) {
            if (s[i] != '-')
                return 0;
        } else if (!((s[i] >= 'A' && s[i] <= 'Z') ||
                     (s[i] >= '0' && s[i] <= '9'))) {
            return 0;
        }
    }

    return (serial_sum(s) % 97u) == 0u;
}

int check_license(void)
{
    char path[260];
    char line[128];
    const char *base = getenv("APPDATA");
    FILE *f;

    if (!base)
        base = ".";

    snprintf(path, sizeof(path), "%s\\.demo\\license.key", base);

    f = fopen(path, "rb");
    if (!f) {
        printf("[license] no key file: %s\n", path);
        return 0;
    }

    line[0] = 0;
    if (!fgets(line, sizeof(line), f)) {
        fclose(f);
        return 0;
    }
    fclose(f);

    line[strcspn(line, "\r\n")] = 0;

    if (!validate_serial(line)) {
        printf("[license] invalid key format\n");
        return 0;
    }

    printf("[license] key accepted\n");
    return 1;
}

int main(void)
{
    printf("DemoApp 1.0 - license check demo\n");

    if (!check_license()) {
        printf("TRIAL MODE - 7 days left.\n");
        printf("Buy at https://example.invalid/buy to unlock export.\n");
        return 1;
    }

    printf("LICENSED - full version unlocked.\n");
    return 0;
}
