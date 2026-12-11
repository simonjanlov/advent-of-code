# TASK: Determine the number of times four hash symbols make up a
# square in a given square map

{ pkgs ? import <nixpkgs> {} }:
with pkgs.lib;
with lists;

let
  input = readFile ../data/day-03_input;

  rowLength = stringLength (elemAt (splitString "\n" input) 0);

  mapAsList = remove "\n" (stringToCharacters input);

  # Fold over the list of chars (topLeftCorner) (but exclude the last
  # item in each row and the entire last row). Each time an item ==
  # "#" then run the "checkSquares" function
  squareCount = foldl
    (acc: object:
      {
        index = acc.index + 1;
        squares = if object == "#"
                     && mod (acc.index + 1 ) rowLength != 0
                     && div acc.index rowLength != (rowLength - 1)
                  then
          acc.squares + (checkSquares acc.index).squares
                  else acc.squares;
      }
    )
    {
      index = 0;
      squares = 0;
    }
    mapAsList;

  # Go through the rest of the row's characters. If one is a "#", run
  # a calculation of bottomLeft index that needs to be "#". If true
  # run another that checks bottomRight. If all are true, increase acc
  # by 1
  checkSquares = topLeftTreeIndex: foldl
    (acc: object:
      {
        topRightTreeIndex = acc.topRightTreeIndex + 1;
        squares = if object == "#"
                     && (isTreeBottomLeft topLeftTreeIndex acc.topRightTreeIndex)
                     && (isTreeBottomRight topLeftTreeIndex acc.topRightTreeIndex)
                  then acc.squares + 1
                  else acc.squares;
      }
    )
    {
      topRightTreeIndex = topLeftTreeIndex + 1;
      squares = 0;
    }
    (remainderOfRow topLeftTreeIndex (lastIndexOfCurrentRow topLeftTreeIndex));

  lastIndexOfCurrentRow = index: ((div index rowLength + 1) * rowLength) - 1;
  remainderOfRow = index: lastIndex: sublist (index + 1) (lastIndex - index) mapAsList;


  isTreeBottomLeft = topLeftIndex: topRightIndex:
    let
      bottomLeftIndex = topLeftIndex + ((topRightIndex - topLeftIndex) * rowLength);
    in
      if bottomLeftIndex < rowLength * rowLength - 1
      then (elemAt mapAsList bottomLeftIndex) == "#"
      else false;

  # Never called if bottomLeft is out of range
  isTreeBottomRight = topLeftIndex: topRightIndex:
    let
      bottomRightIndex = topRightIndex + ((topRightIndex - topLeftIndex) * rowLength);
    in
      (elemAt mapAsList bottomRightIndex) == "#";
in
{
  inherit squareCount;
}
