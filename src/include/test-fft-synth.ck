@import "fft-synth.ck"

// hid
Hid keyboard;
HidMsg kmsg;

// device id
int device;

// args
if( me.args() )
{
    // the keyboard
    me.arg( 0 ) => Std.atoi => device;
}

// open device
if( !keyboard.openKeyboard( device ) )
{
    // bad
    cherr <= "Hid : keyboard '" <= keyboard.name() <= "' not good to go.\n";
    // leave
    me.exit();
}
else 
{
    // good
    cherr <= "Hid : keyboard '" <= keyboard.name() <= "' good to go.\n";
}

// patch
SndBuf sndbuf( "drum.wav" ) => SpecSynth spec( Math.ensurePow2( sndbuf.samples() ) / 32 ) => dac; 


// feedback
spec => Gain feedback( 0.0 ) => DelayA del( 800::ms ) => spec;

// loop
1 => sndbuf.loop;
// play
1.0 => sndbuf.rate;
// overlap
spec.overlap( 0.25 );

// big fft 
<<< "'", spec.size(), "' sized FFT" >>>;

// forever
while( true )
{
    // wait
    keyboard => now;

    // go
    while( keyboard.recv( kmsg ) )
    {
        // button down ?
        if( kmsg.isButtonDown() )
        {
            cherr <= "Hid : button down | ascii: '" <= kmsg.ascii <= "' key: '" <= kmsg.key <= "' which: '" <= kmsg.which <= "'\n";
            // space
            if( kmsg.key == 224 )
            {
                spec.freeze();
            }
            else if( kmsg.key == 226 )
            {
                spec.shift();
            }
            else if( kmsg.ascii == 81 )
            {
                0.0 => feedback.gain;
                <<< "Feedback : ", feedback.gain() >>>;
            }
            else if( kmsg.ascii == 87 )
            {
                Math.clampf( feedback.gain() + 0.05, 0.0, 1.0 ) => feedback.gain;
                <<< "Feedback : ", feedback.gain() >>>;
            }
        }
        else if( kmsg.isButtonUp() )
        {
            cherr <= "Hid : button up | ascii: '" <= kmsg.ascii <= "' key: '" <= kmsg.key <= "' which: '" <= kmsg.which <= "'\n";
            // space
            if( kmsg.key == 224 )
            {
                spec.unfreeze();
            }
            else if( kmsg.key == 226 )
            {
                spec.deshift();
            }
        }
    }
}