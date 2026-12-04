# TASK: Define which three values are the least frequently occuring
# Multiply these values to get the result

{ pkgs ? import <nixpkgs> {} }:
with pkgs.lib;
with lists;

let
  # Store the values in the input file in a list of strings
  listOfVals = remove "" (strings.splitString "\n" (readFile ../data/day-01_input));

  # The function to be used in genAttrs
  # Returns the number of occurances of the currentValue in the given list
  countOccurances = list: currentValue: count (x: x == currentValue) list;

  # Generate attrset where attrnames are the (unique) values from
  # listOfVals and the attrvals are each name's number of occurances
  # in the original list
  occurancesPerValue = attrsets.genAttrs (unique listOfVals) (
    name: countOccurances listOfVals name
  );

  # Return a list of length 3 with the three biggest occurance counts
  bottomThreeOccuranceCounts = take 3 (sort (p: q: p < q) (attrsets.attrValues occurancesPerValue));

  # Filter the occurancesPerValue set for the attrs where the value is
  # in the list of bottomThreeOccuranceCounts. Return the attrnames
  leastOccuringValues = attrsets.attrNames
    (attrsets.filterAttrs
      (n: v: elem v bottomThreeOccuranceCounts)
      occurancesPerValue);

in
{
  # Multiply the three resulting values
  result = foldl (acc: val: acc * toInt val) 1 leastOccuringValues;
}
