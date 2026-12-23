public class SpecSynth extends Chugraph
{
    // in
    inlet => FFT fft => blackhole;
    // out w/ some love
    IFFT ifft => LPF lo( 0.25 * ( second / samp ), 1.0 )  => outlet;

    fun void SpecSynth()
    {
        // cool
        this.size( 2048 );
        // attrocious syntax
        this.window( Windowing.hann( this.size() ) );
        // the tick flies off
        spork ~ 
                tick();
    }

    fun void SpecSynth( int n_size )
    {
        // cool
        this.size( n_size );
        // attrocious syntax
        this.window( Windowing.hann( this.size() ) );
        // the tick flies off
        spork ~ 
                tick();
    }

    // size
    int _size;
    // delta t
    dur hop;
    // [0,1] overlap
    1.0 => float _overlap;
    // array
    complex _buffer[_size];
    // if frozen
    int frozen;

    // window
    fun int window( float window[] )
    {
        // sanity check
        if( window.size() != ( this._size ) )
            return 1;

        // go
        window => fft.window => ifft.window;
        // exit
        return 0;
    }

    fun int overlap( float n_overlap )
    {
        // sanity check
        if( n_overlap <= 0.0 )
            return 1;
        
        // else
        n_overlap => _overlap;
        // exit
        return 0;
    }

    fun float overlap()
    {
        // return
        return _overlap;
    }

    // set block sizes
    fun void size( int n_size )
    {
        // copy
        n_size => _size;
        // set
        _size => fft.size => ifft.size;
        // hop
        _size::samp => hop;
        // set buffer size
        _buffer.size( _size / 2 );
        // clear
        _buffer.zero();
    }

    // return
    fun int size()
    {
        // ay
        return _size;
    }

    // tick
    fun void tick()
    {
        while( true )
        {
            // draw
            fft.upchuck();
            // if frozen(?)
            if( frozen )
            {
                multPhase( fft.cvals(), _buffer, 0.0 );
            }
            // reload
            else
            {
                fft.spectrum( _buffer );
            }
            // shoot
            ifft.transform( _buffer );
            // wait
            hop * _overlap => now;
        }
    }

    // freeze
    fun void freeze()
    {
        1 => frozen;
    }

    // thaw
    fun void unfreeze()
    {
        0 => frozen;
    }

    // zero out phase
    fun static int multPhase( complex a[], complex b[], float alpha )
    {
        // sanity check
        if( a.size() != b.size() )
            return 1;

        // temp
        polar temp[a.size()];

        // do it
        for( int i; i < a.size(); i++ )
        {
            // cast
            a[i] $ polar => temp[i];
            // scale phase
            temp[i].phase * alpha => temp[i].phase;
            // cast pt 4
            temp[i] $ complex => b[i];
        }
        // exit
        return 0;
    }

    // freeze magnitudes
    fun static int copyPhases( complex a[], complex b[] )
    {
        // sanity check
        if( a.size() != b.size() )
            return 1;

        // temp
        polar temp[2][a.size()];

        // do it
        for( int i; i < a.size(); i++ )
        {
            // cast
            a[i] $ polar => temp[0][i];
            // cast pt 2
            b[i] $ polar => temp[1][i];
            // phase copy
            temp[0][i].phase => temp[1][i].phase;
            // cast pt 4
            temp[1][i] $ complex => b[i];
        }
        // exit
        return 0;
    }

    // freeze phases
    fun static int copyMagnitudes( complex a[], complex b[] )
    {
        // sanity check
        if( a.size() != b.size() )
            return 1;

        // temp
        polar temp[2][a.size()];

        // do it
        for( int i; i < a.size(); i++ )
        {
            // cast
            a[i] $ polar => temp[0][i];
            // cast pt 2
            b[i] $ polar => temp[1][i];
            // phase copy
            temp[0][i].mag => temp[1][i].mag;
            // cast pt 4
            temp[1][i] $ complex => b[i];
        }

        // exit
        return 0;
    }

    // squeeze spectrum and repeat it r times
    fun static void repeatSpectrum( complex b[], int r )
    {
        // width
        Math.round( b.size() / r ) $ int => int width;
        // step
        width / r => int step;
        // temp
        complex buf[b.size()];
        // copy
        c_complexArray( b, buf );
        // go
        for( int i; i < b.size(); i++ )
        {
            buf[( i * step ) % b.size()] => b[i];
        }
    }

    // copy complex array
    fun static int c_complexArray( complex a[], complex b[] )
    {
        // sanity check
        if( a.size() != b.size() )
            return 1;
        
        // copy a => b
        for( int i; i < a.size(); i++ )
        {
            a[i] => b[i]; // legitness
        }
        // ok
        return 0;
    }

    // complex => polar
    fun static int complex2polar( complex a[], polar b[] )
    {
        // sanity check
        if( a.size() != b.size() )
            return 1;
        
        // cast and copy
        for( int i; i < a.size(); i++ )
            a[i] $ polar => b[i];
        return 0;
    }

    // polar => complex
    fun static int polar2complex( polar a[], complex b[] )
    {
        // sanity check
        if( a.size() != b.size() )
            return 1;
        
        // cast and copy
        for( int i; i < a.size(); i++ )
            a[i] $ complex => b[i];
        return 0;
    }
}