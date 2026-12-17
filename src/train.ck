// learner
MLP perceptron;
// analysis
SndBuf audio => FFT fft;
// feature vector
FeatureCollector feature => blackhole; 
// patch
fft =^ Centroid centro =^ feature;
fft =^ Chroma chrome =^ feature;
fft =^ Flux flux =^ feature;
fft =^ MFCC mfcc =^ feature;

// mfcc config
18 => mfcc.numCoeffs;
// filters
13 => mfcc.numFilters;

// feature size
feature.upchuck();
feature.fvals().size() => int FEATURE_SIZE;
// cheeky little print message
<<< " - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - " >>>;
<<< "    FeatureCollector : ", FEATURE_SIZE, " input features."       >>>;
<<< " - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - " >>>;
