/*
        plan for training with NRC VAD lexicon:
            convert all phrases into vectors where each character is an ascii value,
            since not all phrases are the same length, zero pad.
            normalize to [-1.0,1.0], 
            pca,
            * it might be better to word2vec the strings and do summation of each word vector in the phrase (or a weighted summation based on semantics?)
            train?
            
*/
// this is ai
MLP perceptron;
// pca
PCA pca;
// word2vec
Word2Vec wordvec;
// reader
FileIO fio;
// tokens
StringTokenizer tokenizer;

// word2vec
"../data/glove-wiki-gigaword-50-pca-3.txt" => string gloveModel;
// data
"../data/NRC-VAD-Lexicon-v2.1/MWE/mwe-NRC-VAD-Lexicon-v2.1.txt" => string trainingData;


// attempt to open
if( !fio.open( trainingData ) ) 
    me.exit();
// we got this far
<<< "FileIO : Data set '", trainingData, "' good to go." >>>;


if( !wordvec.load( gloveModel ) )
    me.exit();
// we got this far again
<<< "Word2Vec : Model '", gloveModel, "' good to go." >>>;
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// here we go
<<< "-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-" >>>;
<<< "                         . . . Tokenizing . . .                        " >>>;
<<< "-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-" >>>;

// matrix
string inMatrix[0];
// feature vectors
float outMatrix[0][3];
// largest string so far
int largestString;

// ok now go
while( fio.more() )
{
    // read line
    fio.readLine() => string line;
    // token
    tokenizer.set( line );

    // accumulate
    string accum;
    // feature vector
    float vector[3];

    // for
    for( int i; i < tokenizer.size(); i++ ) 
    {
        // last three entries are vector values
        if( i < tokenizer.size() - 3 ) 
        {
            tokenizer.get( i ) +=> accum; // this removes spaces, good? bad?
        }
        else
        {
            tokenizer.get( i ).toFloat() => vector[i - tokenizer.size()];
        }
    }

    // larger than the last phrase?
    if( accum.length() > largestString )
        accum.length() => largestString;

    // into the matrix
    inMatrix  << accum;
    outMatrix << vector;
}

inMatrix.size() => int NUM_INPUT_EXAMPLES;
<<< "-=-=-=-=-=-=-=-=-=-=-=-=-=-=--=Finished=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-" >>>;
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// here we go
<<< "-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-" >>>;
<<< "                    . . . Reducing Strings . . .                       " >>>;
<<< "-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-" >>>;
// float string matrix
float normalizedStringMatrix[NUM_INPUT_EXAMPLES][largestString];
// normalize
for( int i; i < NUM_INPUT_EXAMPLES; i++ )
{
    // 2int
    string2int( inMatrix[i] ) @=> int intvec[];
    // zero pad
    zeropad( intvec, largestString ) @=> intvec;
    // normalized
    normalizeASCIIVector( intvec ) @=> float vector[];
    // copy over
    for( int j; j < largestString; j++ )
        vector[j] => normalizedStringMatrix[i][j];
    // print
    // printVector( normalizedStringMatrix[i] );
}
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
// here we go
<<< "-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-" >>>;
<<< "                          . . . Reducing . . .                         " >>>;
<<< "-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-" >>>;

float reducedMatrix[NUM_INPUT_EXAMPLES][20]
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 

// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - 
fun void printVector( float v[] )
{
    for( int i; i < v.size(); i++ )
        cherr <= v[i] <= " ";
    cherr <= IO.nl();
}

fun int[] string2int( string s )
{
    // vector
    int v[s.length()];
    // cycle
    for( int i; i < s.length(); i++ )
    {
        s.charAt( i ) => v[i];
    }
    // return
    return v;
}

fun int[] zeropad( int v[], int length )
{
    // expand (or compress)
    v.size( length );
    // return
    return v;
}

fun float[] normalizeASCIIVector( int v[] )
{
    // return this
    float f[v.size()];
    // cycle
    for( int i; i < v.size(); i++ )
    {
        v[i] / 127.0 => f[i];
    }
    return f;
}

<<< "largest string size was: ", largestString >>>;