@import "fft-synth.ck"

// patch
SndBuf sndbuf( "drum.wav" ) => SpecSynth spec( 2048 ) => dac; 

// loop
1 => sndbuf.loop;
// play
1.0 => sndbuf.rate;

spec.overlap( 0.5 );

while( true )
{
    if( Math.randomf() < 0.5 )
    {
        spec.freeze();
    }
    else
    {
        spec.unfreeze();
    }

    2::second => now;
}