/* AI use disclosure: created with Claude Code (Anthropic CLI agent harness) using the Claude Sonnet 5.5 model. */
/*
 * lhasa_fuzz.c — libFuzzer-style harness for lhasa, driven by AFL++
 * (LLVMFuzzerTestOneInput is called by libAFLDriver.a).
 *
 * Parses an in-memory LHA archive, walks every entry, and decompresses
 * and checksums its payload.
 */

#define _GNU_SOURCE
#include <stdint.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>

#include "lhasa.h"

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
    if (size == 0)
        return 0;

    FILE *fp = fmemopen((void *)data, size, "rb");
    if (fp == NULL)
        return 0;

    LHAInputStream *stream = lha_input_stream_from_FILE(fp);
    if (stream == NULL) {
        fclose(fp);
        return 0;
    }

    LHAReader *reader = lha_reader_new(stream);
    if (reader == NULL) {
        lha_input_stream_free(stream);
        fclose(fp);
        return 0;
    }

    LHAFileHeader *header;

    while ((header = lha_reader_next_file(reader)) != NULL) {
        /* Decompress the entry and verify its checksum. */
        (void)lha_reader_check(reader, NULL, NULL);
    }

    lha_reader_free(reader);
    lha_input_stream_free(stream);
    fclose(fp);
    return 0;
}
