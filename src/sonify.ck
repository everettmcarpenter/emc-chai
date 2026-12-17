// file reader
FileIO fio;

/*
        idea:
            process lines of a text file
            divide each line into n number of parts
            find a way to measure each part, maybe through coherence
            the first line sets the frequencies of n number of oscillators
            each subsequent line is divided into n number of parts, and the measure upon each part is a delta of the corresponding oscillators pitch

            such that each line dictates the trajectory of n oscillators via it's content
*/