/*
 * Copyright 2020, Gerwin Klein <lsf@jflex.de>
 * SPDX-License-Identifier: BSD-3-Clause
 */

package de.jflex.testcase.bol;

%%

%public
%class Bol2Scanner
%implements de.jflex.testing.scan.TestScanner
%type State

%unicode

%%

^"hello"   { return State.HELLO_AT_BOL; }
"hello"    { return State.HELLO_SIMPLY; }

[^]        { return State.OTHER; }

<<EOF>>    { return State.END_OF_FILE; }
