/*
 * Copyright 2020, Gerwin Klein <lsf@jflex.de>
 * SPDX-License-Identifier: BSD-3-Clause
 */

package de.jflex.testcase.genlook2;

%%

%public
%class Genlook2
%implements de.jflex.testing.scan.TestScanner
%integer

%char
%counter_methods

%unicode

%buffer 10

%states YYINITIAL

%%

<YYINITIAL> {
  "a"+/"b"+    { /* match should never contain a 'b', which is lookahead only */ return 1; }

  [^]          { /* no lookahead */ return 0; }
}
