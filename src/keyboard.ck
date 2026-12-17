// keyboard
Hid keyboard;
// keyboard message buffer
HidMsg keymsg;

// file output
FileIO fio;

// perceptron
// MLP perceptron;

// which keyboard
0 => int device;
// name of output file
string name;
// get from command line
if( me.args() ) { me.arg( 0 ) => Std.atoi => device; me.arg( 1 ) => name; }

// open keyboard (get device number from command line)
if( !keyboard.openKeyboard( device ) ) me.exit();
<<< "keyboard '" + keyboard.name() + "' ready", "" >>>;

// open
if( !fio.open( "../data/"+name+".txt", IO.WRITE ) ) me.exit();
<<< "file '" + "../data/"+name+".txt" + "' ready", "" >>>;

// return ascii
10 => int RETURN_ASCII;
// escape 
27 => int ESCAPE_ASCII;
// backspace
8 => int BACKSPACE_ASCII;
// size of phrase
256 => int PHRASE_SIZE;
// sequence of ascii characters
int phrase[0];
// shift modifier
int SHIFT_MODIFIER;
// shift usb code
225 => int SHIFT_USB_CODE;

// infinite event loop
while( true )
{
    // wait on event
    keyboard => now;

    // get one or more messages
    while( keyboard.recv( keymsg ) )
    {
        // check for action type
        if( keymsg.isButtonDown() )
        {
            // char
            keymsg.ascii => int char;
            // escape
            if( char == ESCAPE_ASCII )
            {
                fio.close();
                me.exit();
            }
            // depress shift key
            if( keymsg.key == SHIFT_USB_CODE )
            {
                1 => SHIFT_MODIFIER;
            }
            // if we press return
            else if( char == RETURN_ASCII )
            {
                // zero pad
                if( phrase.size() != PHRASE_SIZE )
                    zeropad( phrase ); 

                // write to file
                fio <= intToString( phrase ) <= IO.nl();

                // on screen
                cherr <= IO.nl();

                // clear it
                phrase.size( 0 );
            }
            // if we press backspace
            else if( char == BACKSPACE_ASCII )
            {
                phrase.popBack();
                
                // print to screen
                printPhrase( phrase );
            }
            // if our phrase has not finished
            // using else if allows us to not enter return or shift characters 
            else if( phrase.size() < PHRASE_SIZE )
            {
                if( char >= 65 && char <= 90 && !SHIFT_MODIFIER )
                    32 +=> char;
                
                // push in
                phrase << char;

                // print to screen
                printPhrase( phrase );
            }
            if( phrase.size() == PHRASE_SIZE )
            {
                // on screen
                cherr <= IO.nl();

                // clear it
                phrase.size( 0 );
            }

            
            // print
            // <<< "down:", keymsg.which, "(code)", keymsg.key, "(usb key)", keymsg.ascii, "(ascii)" >>>;
        }
        else if( keymsg.isButtonUp() )
        {
            // release shift key
            if( keymsg.key == SHIFT_USB_CODE )
            {
                0 => SHIFT_MODIFIER;
            }
        }
    }
}

fun void zeropad( int p[] )
{
    p.size( PHRASE_SIZE );
}

fun string intToString( int p[] )
{
    string buffer;
    // convert to string
    for( int i; i < p.size(); i++ )
    {
        buffer.appendChar( p[i] );
    }
    return buffer;
}

fun void printPhrase( int p[] )
{   
    // convert to string
    intToString( p ) => string buffer;
    
    // print
    cherr <= IO.nl() <= buffer;
}

fun void printASCII( int code )
{
    // find the string associated with that ascii code
    " " => string character;
    // set. this is bunk
    character.setCharAt( 0, code );
    // print
    cherr <= character;
}

fun void flush( int lines )
{
    for( int i; i < lines; i++ )
        cherr <= IO.nl();
}