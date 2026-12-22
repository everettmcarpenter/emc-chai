@import "include/fft-synth.ck"

// audio input into a FFT
adc => FFT fft;
// a thing for collecting multiple features into one vector
FeatureCollector combo => blackhole;
// add spectral feature: Centroid
fft =^ Centroid centroid =^ combo;
// add spectral feature: Flux
fft =^ Flux flux =^ combo;
// add spectral feature: RMS
fft =^ RMS rms =^ combo;
// add spectral feature: MFCC
fft =^ MFCC mfcc =^ combo;


// mfcc
20 => mfcc.numCoeffs;
14 => mfcc.numFilters;

// get dim number
combo.upchuck();
combo.fvals().size() => int NUM_DIMENSIONS;

// size
2048 => fft.size;
// window
Windowing.hann(fft.size()) => fft.window;
// hopscotch
2048::samp => dur HOP;

while( true )
{
    // up
    combo.upchuck();
    // forward
    HOP => now;

    for( int i; i < combo.fvals().size(); i++ )
        cherr <= combo.fval( i ) <= " ";
    
    cherr <= IO.nl();
}