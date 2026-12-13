/*
 * Copyright (C) 2009-2013 Steve Rowe <sarowe@gmail.com>
 * Copyright (C) 2020 Google, LLC.
 *
 * SPDX-License-Identifier: BSD-3-Clause
 */
package de.jflex.ucd_generator.scanner;

import de.jflex.ucd.CodepointRange;
import de.jflex.ucd.NamedCodepointRange;
import de.jflex.ucd_generator.ucd.UnicodeData;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.SortedSet;
import java.util.TreeSet;

/**
 * Scans the common multiple binary property Unicode.org data file format.
 *
 * <p>Since Unicode 15.1, {@code DerivedCoreProperties.txt} also has an enumerated property, {@code
 * InCB}, whose lines have the value as a third field and whose default value is in a {@code
 * @missing} line.
 */
abstract class AbstractBinaryPropertiesFileScanner {

  private final UnicodeData unicodeData;

  String propertyName;
  String propertyValue;
  int start;
  int end;

  private final HashMap<String, SortedSet<CodepointRange>> properties = new HashMap<>();

  /** The listed ranges of each enumerated property, with their values. */
  private final Map<String, SortedSet<NamedCodepointRange<String>>> enumProperties =
      new LinkedHashMap<>();

  /** The default value of each enumerated property. */
  private final Map<String, String> defaultPropertyValues = new HashMap<>();

  public AbstractBinaryPropertiesFileScanner(UnicodeData unicodeData) {
    this.unicodeData = unicodeData;
  }

  public void addPropertyIntervals() {
    for (Map.Entry<String, SortedSet<CodepointRange>> property : properties.entrySet()) {
      String currentPropertyName = property.getKey();
      SortedSet<CodepointRange> intervals = property.getValue();
      int prevEnd = -1;
      int prevStart = -1;
      for (CodepointRange interval : intervals) {
        if (prevEnd == -1) {
          prevStart = interval.start();
        } else if (interval.start() > prevEnd + 1) {
          unicodeData.addBinaryPropertyInterval(currentPropertyName, prevStart, prevEnd);
          prevStart = interval.start();
        }
        prevEnd = interval.end();
      }
      // Add final interval
      unicodeData.addBinaryPropertyInterval(currentPropertyName, prevStart, prevEnd);
    }
    properties.clear();
    addEnumPropertyIntervals();
  }

  /** Adds the enumerated properties. */
  private void addEnumPropertyIntervals() {
    for (Map.Entry<String, SortedSet<NamedCodepointRange<String>>> property :
        enumProperties.entrySet()) {
      String name = property.getKey();
      String defaultValue = defaultPropertyValues.get(name);
      if (defaultValue == null) {
        throw new IllegalStateException("No @missing line for property " + name);
      }
      int prevEnd = -1;
      for (NamedCodepointRange<String> interval : property.getValue()) {
        if (interval.start() > prevEnd + 1) {
          unicodeData.addEnumPropertyInterval(
              name, defaultValue, prevEnd + 1, interval.start() - 1);
        }
        unicodeData.addEnumPropertyInterval(
            name, interval.name(), interval.start(), interval.end());
        prevEnd = interval.end();
      }
      if (prevEnd < unicodeData.maximumCodePoint()) {
        unicodeData.addEnumPropertyInterval(
            name, defaultValue, prevEnd + 1, unicodeData.maximumCodePoint());
      }
    }
    enumProperties.clear();
  }

  /**
   * Records the default value of an enumerated property.
   *
   * @param missingLine e.g. {@code # @missing: 0000..10FFFF; InCB; None}
   */
  public void addDefaultPropertyValue(String missingLine) {
    String[] fields = missingLine.split(";");
    defaultPropertyValues.put(fields[1].trim(), fields[2].trim());
  }

  public void addCurrentEnumInterval() {
    enumProperties
        .computeIfAbsent(propertyName, k -> new TreeSet<>(NamedCodepointRange.START_COMPARATOR))
        .add(NamedCodepointRange.create(propertyValue, start, end));
  }

  public void addCurrentInterval() {
    SortedSet<CodepointRange> intervals =
        properties.computeIfAbsent(propertyName, k -> new TreeSet<>(CodepointRange.COMPARATOR));
    intervals.add(CodepointRange.create(start, end));
  }
}
