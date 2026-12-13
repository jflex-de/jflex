/*
 * Copyright (C) 2009-2013 Steve Rowe <sarowe@gmail.com>
 * Copyright (C) 2020 Google, LLC.
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */
package de.jflex.ucd_generator.scanner;

import de.jflex.ucd_generator.ucd.UnicodeData;

%%

%final
%class BinaryPropertiesFileScanner
%extends AbstractBinaryPropertiesFileScanner
%ctorarg UnicodeData unicodeData

%unicode
%eofclose

%state BEGIN_RANGE, END_RANGE, PROPERTY_NAME, PROPERTY_VALUE

%int
%function scan


%init{
  super(unicodeData);
%init}

Hex = [0-9A-Fa-f]{4,6}
Spaces = [ \t]*
NL = \n | \r | \r\n
ItemSeparator = {Spaces} ";" {Spaces}
Name = [^ \t\r\n#;]+

%%

<YYINITIAL> {
  /* # @missing: 0000..10FFFF; InCB; None */
  "#" {Spaces} "@missing:" {Spaces} {Hex} ".." {Hex} {ItemSeparator} {Name} {ItemSeparator} {Name} {Spaces} {NL}
                           { addDefaultPropertyValue(yytext()); }

  {Spaces} ("#" .*)? {NL} { }

  {Hex} { start = Integer.parseInt(yytext(), 16); yybegin(BEGIN_RANGE); }
}

<BEGIN_RANGE> {
  ".." { yybegin(END_RANGE); }

  {ItemSeparator} { end = start; yybegin(PROPERTY_NAME); }
}

<END_RANGE> {
  {Hex} { end = Integer.parseInt(yytext(), 16); }

  {ItemSeparator} { yybegin(PROPERTY_NAME); }
}

<PROPERTY_NAME> {
  {Name}   { propertyName = yytext(); }

  /* 094D ; InCB; Linker: an enumerated property, in DerivedCoreProperties.txt since Unicode 15.1 */
  {ItemSeparator} { yybegin(PROPERTY_VALUE); }

  {Spaces} ("#" .*)? {NL} { addCurrentInterval(); yybegin(YYINITIAL); }
}

<PROPERTY_VALUE> {
  {Name}   { propertyValue = yytext(); }

  {Spaces} ("#" .*)? {NL} { addCurrentEnumInterval(); yybegin(YYINITIAL); }
}

<YYINITIAL> {
  <PROPERTY_NAME> {
    <PROPERTY_VALUE> {
      <<EOF>> { addPropertyIntervals(); return 0; }
    }
  }
}
