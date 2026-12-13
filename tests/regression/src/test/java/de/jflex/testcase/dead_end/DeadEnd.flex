/*
 * Copyright 2026, Gerwin Klein
 * SPDX-License-Identifier: BSD-3-Clause
 */

package de.jflex.testcase.dead_end;

%%

%public
%class DeadEnd
%implements de.jflex.testing.scan.TestScanner
%integer

%unicode

%%

// [] does match anything, so this rule never matches
"ab" [] "c"         { return 1; }

"a"                 { return 2; }

[^]                 { return 0; }
