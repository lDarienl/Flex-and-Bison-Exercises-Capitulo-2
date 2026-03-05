%option noyywrap nodefault yylineno
%x IFILE

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct bufstack {
  struct bufstack *prev;
  YY_BUFFER_STATE bs;
  int lineno;
  char *filename;
  FILE *f;
} *curbs = 0;

char *curfilename;

static int newfile(char *fn);
static int popfile(void);
%}

%%

^[ \t]*\#[ \t]*include[ \t]*[\"<]     { BEGIN(IFILE); }

<IFILE>[^ \t\n\">]+              {
                                   int c;
                                   while ((c = input()) != 0 && c != '\n') ;
                                   if (c == '\n') yylineno++;
                                   if (!newfile(strdup(yytext))) yyterminate();
                                   BEGIN(INITIAL);
                                 }

<IFILE>.|\n                      { fprintf(stderr, "%4d bad include line\n", yylineno); yyterminate(); }

<<EOF>>                          { if (!popfile()) yyterminate(); }

^\n                              { fprintf(yyout, "%4d \n", yylineno); yylineno++; }

^[^\n]+                          { fprintf(yyout, "%4d %s", yylineno, yytext); }

\n                               { ECHO; yylineno++; }

[^\n]+                           { ECHO; }

%%

int main(int argc, char **argv)
{
  if (argc < 2) {
    fprintf(stderr, "need filename\n");
    return 1;
  }
  if (newfile(argv[1])) yylex();
  return 0;
}

static int newfile(char *fn)
{
  FILE *f = fopen(fn, "r");
  struct bufstack *bs = (struct bufstack*)malloc(sizeof(struct bufstack));

  if (!f) { perror(fn); return 0; }
  if (!bs) { perror("malloc"); exit(1); }

  if (curbs) curbs->lineno = yylineno;

  bs->prev = curbs;
  bs->bs = yy_create_buffer(f, YY_BUF_SIZE);
  bs->f = f;
  bs->filename = fn;

  yy_switch_to_buffer(bs->bs);
  curbs = bs;

  yylineno = 1;
  curfilename = fn;
  return 1;
}

static int popfile(void)
{
  struct bufstack *bs = curbs;
  struct bufstack *prevbs;

  if (!bs) return 0;

  fclose(bs->f);
  yy_delete_buffer(bs->bs);

  prevbs = bs->prev;
  free(bs);

  if (!prevbs) return 0;

  yy_switch_to_buffer(prevbs->bs);
  curbs = prevbs;

  yylineno = curbs->lineno;
  curfilename = curbs->filename;
  return 1;
}
