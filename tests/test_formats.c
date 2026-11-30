#include "test.h"

#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <sys/wait.h>

#include "formats.h"
#include "json.h"
#include "sheet.h"
#include "tam.h"

void test_formats(void)
{
    char err[256] = "";

    /* JSON from a FIFO (as from <(cmd)) loads; tam_fs_read alone refuses
     * anything but a regular file. */
    {
        char fifo[] = "/tmp/td-fifo-XXXXXX";
        int tmpfd = mkstemp(fifo);
        TD_CHECK(tmpfd >= 0);
        close(tmpfd);
        unlink(fifo);
        TD_CHECK(mkfifo(fifo, 0600) == 0);
        pid_t pid = fork();
        if (pid == 0) {
            int w = open(fifo, O_WRONLY);
            static const char doc[] = "[{\"k\": 1}, {\"k\": 2}, {\"k\": 3}]";
            if (w >= 0 && write(w, doc, sizeof(doc) - 1) == (ssize_t)(sizeof(doc) - 1))
                _exit(0);
            _exit(1);
        }
        td_sheet_t *s = td_json_load_file(fifo, false, err, sizeof(err));
        int status = 0;
        waitpid(pid, &status, 0);
        TD_CHECK(s != NULL);
        if (s) {
            TD_CHECK_INT(s->nrows, 3);
            td_sheet_free(s);
        }
        unlink(fifo);
    }

    /* JSON array of objects */
    {
        static const char j[] =
            "[{\"id\": 1, \"name\": \"alpha\", \"score\": 9.5},"
            " {\"id\": 2, \"name\": \"beta\", \"extra\": true}]";
        td_sheet_t *s = td_json_load_mem("j", NULL, j, sizeof(j) - 1, false,
                                         err, sizeof(err));
        tam_str_t out;
        td_sheet_t *reloaded;

        TD_CHECK(s != NULL);
        TD_CHECK_INT(s->nrows, 2);
        TD_CHECK_INT(s->ncols, 4);
        TD_CHECK_STR(s->cols[0].name, "id");
        TD_CHECK_STR(s->cols[3].name, "extra");

        out = td_json_format_sheet(s, false);
        TD_CHECK(out != NULL);
        reloaded = td_json_load_mem("j2", NULL, out, tam_str_len(out), false,
                                    err, sizeof(err));
        TD_CHECK(reloaded != NULL);
        TD_CHECK_INT(reloaded->nrows, 2);
        TD_CHECK_INT(reloaded->ncols, 4);
        td_sheet_free(reloaded);
        tam_str_free(out);
        td_sheet_free(s);
    }

    /* JSONL */
    {
        static const char jl[] =
            "{\"k\": \"a\", \"v\": 10}\n"
            "{\"k\": \"b\", \"v\": 20}\n";
        td_sheet_t *s = td_json_load_mem("jl", NULL, jl, sizeof(jl) - 1, true,
                                         err, sizeof(err));
        tam_str_t out;

        TD_CHECK(s != NULL);
        TD_CHECK_INT(s->nrows, 2);
        TD_CHECK_INT(s->ncols, 2);
        out = td_json_format_sheet(s, true);
        TD_CHECK(out != NULL);
        tam_str_free(out);
        td_sheet_free(s);
    }

    /* JSONL: mixed key order, nested object, final line without newline */
    {
        static const char jl[] =
            "{\"b\": 1, \"a\": 2}\n"
            "{\"a\": 3, \"nested\": {\"x\": 1}, \"b\": 4}";
        td_sheet_t *s = td_json_load_mem("jl2", NULL, jl, sizeof(jl) - 1, true,
                                         err, sizeof(err));
        char buf[64];

        TD_CHECK(s != NULL);
        TD_CHECK_INT(s->nrows, 2);
        TD_CHECK_INT(s->ncols, 3);
        TD_CHECK_STR(s->cols[0].name, "b");
        TD_CHECK_STR(s->cols[1].name, "a");
        TD_CHECK_STR(s->cols[2].name, "nested");
        TD_CHECK_INT(td_sheet_get_cell(s, 0, 0).as.i, 1);
        TD_CHECK_INT(td_sheet_get_cell(s, 1, 1).as.i, 3);
        td_val_format(td_sheet_get_cell(s, 1, 2), TD_TYPE_STR, buf, sizeof(buf));
        TD_CHECK(strstr(buf, "\"x\"") != NULL);
        td_sheet_free(s);
    }

    /* JSONL: CRLF, non-object line, malformed line keeps error text */
    {
        static const char jl[] =
            "{\"k\": 1}\r\n"
            "42\r\n"
            "{\"k\": 3}\n";
        td_sheet_t *s = td_json_load_mem("jl3", NULL, jl, sizeof(jl) - 1, true,
                                         err, sizeof(err));
        char buf[64];

        TD_CHECK(s != NULL);
        TD_CHECK_INT(s->nrows, 3);
        TD_CHECK_STR(s->cols[0].name, "k");
        TD_CHECK_INT(td_sheet_get_cell(s, 0, 0).as.i, 1);
        /* Non-object lands in the value column. */
        {
            size_t value_col = SIZE_MAX;

            for (size_t c = 0; c < s->ncols; c++) {
                if (strcmp(s->cols[c].name, "value") == 0)
                    value_col = c;
            }
            TD_CHECK(value_col != SIZE_MAX);
            TD_CHECK_INT(td_sheet_get_cell(s, 1, value_col).as.i, 42);
        }
        (void)buf;
        td_sheet_free(s);

        err[0] = '\0';
        s = td_json_load_mem("bad", NULL, "{", 1, true, err, sizeof(err));
        TD_CHECK(s == NULL);
        TD_CHECK(err[0] != '\0');
    }

    /* INI via libtam */
    {
        static const char ini[] =
            "[server]\nhost = localhost\nport = 8080\n";
        td_sheet_t *s = td_ini_load_mem("cfg", NULL, ini, sizeof(ini) - 1,
                                        err, sizeof(err));
        char buf[64];

        TD_CHECK(s != NULL);
        TD_CHECK_INT(s->nrows, 2);
        TD_CHECK_INT(s->ncols, 3);
        td_val_format(td_sheet_get_cell(s, 0, 0), TD_TYPE_STR, buf, sizeof(buf));
        TD_CHECK_STR(buf, "server");
        td_val_format(td_sheet_get_cell(s, 1, 2), TD_TYPE_STR, buf, sizeof(buf));
        TD_CHECK_STR(buf, "8080");
        td_sheet_free(s);
    }

    /* Fixed-width table */
    {
        static const char fwf[] =
            "ID   NAME     SCORE\n"
            "1    Alice    98.5\n"
            "2    Bob      87.0\n";
        td_sheet_t *s = td_fwf_load_mem("fwf", NULL, fwf, sizeof(fwf) - 1, true,
                                        err, sizeof(err));
        char buf[64];

        TD_CHECK(s != NULL);
        TD_CHECK_INT(s->nrows, 2);
        TD_CHECK_INT(s->ncols, 3);
        TD_CHECK_STR(s->cols[0].name, "ID");
        TD_CHECK_STR(s->cols[1].name, "NAME");
        TD_CHECK_STR(s->cols[2].name, "SCORE");
        td_val_format(td_sheet_get_cell(s, 1, 1), TD_TYPE_STR, buf, sizeof(buf));
        TD_CHECK_STR(buf, "Bob");
        td_sheet_free(s);
    }

    /* Format detection */
    TD_CHECK_INT(td_format_from_path("a.json"), TD_FMT_JSON);
    TD_CHECK_INT(td_format_from_path("a.jsonl"), TD_FMT_JSONL);
    TD_CHECK_INT(td_format_from_path("a.ini"), TD_FMT_INI);
    TD_CHECK_INT(td_format_from_path("a.fwf"), TD_FMT_FWF);
}
