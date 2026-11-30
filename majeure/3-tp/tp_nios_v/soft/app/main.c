#include <unistd.h> // for usleep

#include "system.h"
#include "altera_avalon_pio_regs.h"


int main (void)
{
	int w = 0;

    int l[9];

    for(int i; i<9;i++){
        l[i]=0;
    }
    while(w <10 ){

        if(w == 9){
            w = 0;
        }

        l[w] = 1 - l[w];
        w++;
    }

	return 0;
}
