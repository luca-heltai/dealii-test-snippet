#!/bin/bash
oldtestrel=$1
newtestrel=$2
oldtest="$(cd "$(dirname "$oldtestrel")"; pwd)/$(basename "$oldtestrel")"
newtest="$(cd "$(dirname "$newtestrel")"; pwd)/$(basename "$newtestrel")"
snippetdir=$SNIPPET_DIR
if [ -z "$snippetdir" ];  then 
	snippetdir=~/c++/snippets/
fi
if [ -f $oldtest ]; then 
  extension=""
  for option in "${@:3}"; do
      if [[ $option == *"mpirun"* ]]; then
  	extension=$extension.$option
      else
  	extension=$extension.with_$option=on
      fi
  done
  output=${newtest/\.cc/$extension.output}
  cp $oldtest $newtest
  echo Created $newtest
  touch $output
  echo Created $output 
  git add $newtest
  git add $output
  echo $output > $SNIPPET_DIR/.dealii_output_file
  echo Stored name in $SNIPPET_DIR/.dealii_output_file
  ln -sf $newtest $SNIPPET_DIR/snippet.cc
  echo Linked  $SNIPPET_DIR/snippet.cc
  echo When you are done, run copy_output.sh in the directory containing the accepted output file
else
    echo File 
    echo $oldtest 
    echo does not exist. Make sure you don\'t specify the number and the extension.
fi
