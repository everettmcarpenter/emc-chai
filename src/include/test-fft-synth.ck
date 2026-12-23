@import "fft-synth.ck"

// patch
SndBuf sndbuf( "beer.wav" ) => SpecSynth spec( Math.ensurePow2( sndbuf.samples() ) ) => dac; 

// loop
1 => sndbuf.loop;
// play
1.0 => sndbuf.rate;

spec.overlap( 0.25 );

<<< "'", Math.ensurePow2( sndbuf.samples() ), "' sized FFT" >>>;

while( true )
{
    if( Math.randomf() < 0.2 )
    {
        spec.freeze();
        <<< "froze" >>>;
    }
    else
    {
        spec.unfreeze();
        <<< "unfroze" >>>;
    }

    2::second => now;
}