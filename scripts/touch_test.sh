newtestrel=$1
newtest="$(cd "$(dirname "$newtestrel")"; pwd)/$(basename "$newtestrel")"

extension=""
for option in "${@:2}"; do
    if [[ $option == *"mpirun"* ]]; then
extension=$extension.$option
    else
extension=$extension.with_$option=true
    fi
done
output=${newtest/\.cc/$extension.output}
echo Touched:
echo $newtest
echo $output 
touch $newtest
touch $output
git add $newtest
git add $output
echo $output > ~/.dealii_output_file
ln -sf $newtest ~/c++/snippets/snippet.cc