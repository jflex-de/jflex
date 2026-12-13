/*
 * Copyright 2020, Gerwin Klein <lsf@jflex.de>
 * SPDX-License-Identifier: BSD-3-Clause
 */

package de.jflex.testcase.caseless_jflex;

%%

%public
%class CaselessScanner
%implements de.jflex.testing.scan.TestScanner

%type State

%unicode

%ignorecase

NL = \r|\n|\r\n

%%

a          { return State.A; }
[a-z]+     { return State.WORD;  }
"hello"    { return State.HELLO;   }

{NL}       { return State.NEW_LINE; }
.          { return State.OTHER; }

<<EOF>>    { return State.END_OF_FILE; }
