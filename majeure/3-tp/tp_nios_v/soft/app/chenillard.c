#include <unistd.h> // for usleep

#include "system.h"
#include "altera_avalon_pio_regs.h"


int main (void)
{
	int w = 0;
    int x = 0;
    int c = 0;


    while(x <10 ){

        IOWR_ALTERA_AVALON_PIO_DATA(PIO_0_BASE,w);

        if(c == 0){
            w = w * 2 + 1;
        }
        else{
            w = w / 2;
        }
        
        x++;
        if(x == 10){
            x=0;
            c = 1 -c;
        }
        usleep(100000);
    }

	return 0;
}
