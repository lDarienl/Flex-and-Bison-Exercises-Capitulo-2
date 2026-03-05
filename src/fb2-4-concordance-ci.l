%option noyywrap nodefault yylineno

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <ctype.h>

struct symbol {
  char *name;
  struct ref *reflist;
};

struct ref {
  struct ref *next;
  char *filename;
  int flags;
  int lineno;
};

#define NHASH 9997
static struct symbol symtab[NHASH];

static unsigned symhash(char *sym);
static struct symbol *lookup(char *sym);
static void addref(int lineno, char *filename, char *word, int flags);
static void printrefs(void);
static int symcompare(const void *xa, const void *xb);

char *curfilename;
%}

%%

a|an|and|are|as|at|be|but|for|in|is|it|of|on|or|that|the|this|to    { }

[A-Za-z]+(\'(s|t))?                                                   { addref(yylineno, curfilename, yytext, 0); }

.|\n                                                               { }

%%

int main(int argc, char **argv)
{
  int i;

  if (argc < 2) {
    curfilename = "(stdin)";
    yylineno = 1;
    yylex();
  } else {
    for (i = 1; i < argc; i++) {
      FILE *f = fopen(argv[i], "r");
      if (!f) { perror(argv[i]); return 1; }
      curfilename = argv[i];
      yyrestart(f);
      yylineno = 1;
      yylex();
      fclose(f);
    }
  }

  printrefs();
  return 0;
}

static unsigned symhash(char *sym)
{
  unsigned int hash = 0;
  unsigned c;
  while ((c = (unsigned char)*sym++)) {
    hash = hash * 9u ^ (unsigned)tolower((int)c);
  }
  return hash;
}

static struct symbol *lookup(char *sym)
{
  struct symbol *sp = &symtab[symhash(sym) % NHASH];
  int scount = NHASH;

  while (--scount >= 0) {
    if (sp->name && !strcasecmp(sp->name, sym)) return sp;

    if (!sp->name) {
      sp->name = strdup(sym);
      sp->reflist = 0;
      return sp;
    }

    if (++sp >= symtab + NHASH) sp = symtab;
  }

  fputs("symbol table overflow\n", stderr);
  abort();
}

static void addref(int lineno, char *filename, char *word, int flags)
{
  struct ref *r;
  struct symbol *sp = lookup(word);

  if (sp->reflist &&
      sp->reflist->lineno == lineno &&
      sp->reflist->filename == filename) return;

  r = (struct ref*)malloc(sizeof(struct ref));
  if (!r) { fputs("out of space\n", stderr); abort(); }

  r->next = sp->reflist;
  r->filename = filename;
  r->lineno = lineno;
  r->flags = flags;
  sp->reflist = r;
}

static int symcompare(const void *xa, const void *xb)
{
  const struct symbol *a = (const struct symbol*)xa;
  const struct symbol *b = (const struct symbol*)xb;

  if (!a->name) return b->name ? 1 : 0;
  if (!b->name) return -1;

  return strcasecmp(a->name, b->name);
}

static void printrefs(void)
{
  struct symbol *sp;

  qsort(symtab, NHASH, sizeof(struct symbol), symcompare);

  for (sp = symtab; sp < symtab + NHASH && sp->name; sp++) {
    char *prevfn = NULL;

    struct ref *rp = sp->reflist;
    struct ref *rpp = 0;
    struct ref *rpn;

    while (rp) {
      rpn = rp->next;
      rp->next = rpp;
      rpp = rp;
      rp = rpn;
    }

    printf("%10s", sp->name);
    for (rp = rpp; rp; rp = rp->next) {
      if (rp->filename == prevfn) {
        printf(" %d", rp->lineno);
      } else {
        printf(" %s:%d", rp->filename, rp->lineno);
        prevfn = rp->filename;
      }
    }
    printf("\n");
  }
}
