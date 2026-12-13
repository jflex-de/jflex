/*
 * Copyright 2020, Gerwin Klein <lsf@jflex.de>
 * SPDX-License-Identifier: BSD-3-Clause
 */

package de.jflex.testcase.action_pipe;

%%

%public
%class EofPipeAction
%implements de.jflex.testing.scan.TestScanner

%int

LineTerminator = \r|\n|\r\n

Identifier = [:jletter:][:jletterdigit:]*


%%

{Identifier}     { return 1; }

<<EOF>>          |
{LineTerminator} { return 0; }

[^]              { /* no action */ }
