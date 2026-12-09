# Sort the programList to get the longest total distance

{ pkgs ? import <nixpkgs> {} }:
with pkgs.lib;
with lists;

let
  # Define the initial pattern
  waypointPattern = ["r" "o" "y" "g" "b" "v"];

  # Stores the program as a list of chars
  programList = remove "\n" (strings.stringToCharacters (readFile ../data/day-02_input));

  listsGroupedByChar = groupBy (x: x) (naturalSort programList);

  # Creates the reordered programList
  longestDistanceList =
    foldl
      (accList: waypoint:
        if listsGroupedByChar ? ${waypoint} then
          accList ++ listsGroupedByChar.${waypoint}
        else accList)
      # Init value is the list contining all occurances of "r"
      listsGroupedByChar.r
      # Fold over
      (reverseList (drop 1 waypointPattern));

  # Calculates the distance between any two points in the
  # waypointPattern
  calcDistance = currentPoint: nextPoint:
    let
      currentIndex = findFirstIndex (c: c == currentPoint) null waypointPattern;
      nextIndex = findFirstIndex (c: c == nextPoint) null waypointPattern;
    in
      if currentIndex == nextIndex
      then
        length waypointPattern
      else
        mod ((length waypointPattern) + nextIndex - currentIndex) (length waypointPattern);
in
{
  # Folds over the reordered list of waypoints and adds the distance
  # between current and next to the counter for each
  # iteration. Returns the nextPoint as the new currentPoint
  result = foldl
    (acc: nextPoint: {
      distanceCount = acc.distanceCount + calcDistance acc.currentPoint nextPoint;
      currentPoint = nextPoint;
    })
    {
      distanceCount = 0;
      currentPoint = "r";
    }
    longestDistanceList;
}
