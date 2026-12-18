// file reader
FileIO fio;

// fft

/*
        idea:
            process lines of a text file
            divide each line into n number of parts
            find a way to measure each part, maybe through coherence
            the first line sets the frequencies of n number of oscillators
            each subsequent line is divided into n number of parts, and the measure upon each part is a delta of the corresponding oscillators pitch

            such that each line dictates the trajectory of n oscillators via it's content

            perhaps use an n point fft
            
            example::
                input: 'what'
                process: one word, find a measure on it and apply the measurement to all points in the fft as a delta
                         apply this delta over the time between this message and the one before it
*/