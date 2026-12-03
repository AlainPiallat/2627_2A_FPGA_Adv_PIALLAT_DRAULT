#include <unistd.h> // for usleep

#include "system.h"
#include "altera_avalon_pio_regs.h"

#include "altera_avalon_i2c.h"


int main (void)
{
	alt_u8 txbuffer[6];
  	alt_u8 rxbuffer[6];
  	int i;
  	ALT_AVALON_I2C_STATUS_CODE status;

	ALT_AVALON_I2C_DEV_t* i2c_dev;
	i2c_dev = alt_avalon_i2c_open("/dev/i2c_0");

	alt_avalon_i2c_master_target_set(i2c_dev,0x53);


	txbuffer[0] = 0x2D;
	txbuffer[1] = 0x08;
	alt_avalon_i2c_master_tx(i2c_dev,txbuffer,2,ALT_AVALON_I2C_NO_INTERRUPTS);


	int16_t x, y, z;

	int w =0;
	while(1){

		txbuffer[0] = 0x32;

		alt_avalon_i2c_master_tx_rx(i2c_dev, txbuffer, 1, rxbuffer, 6, ALT_AVALON_I2C_NO_INTERRUPTS);

		x = (rxbuffer[1] << 8) + rxbuffer[0];
		y = (rxbuffer[3] << 8) + rxbuffer[2];
		z = (rxbuffer[5] << 8) + rxbuffer[4];

		printf("Hello, world!\n");
		printf("%d = x; %d =y;%d =z\n",x,y,z);


		w = (y + 256)/64 +1;

		IOWR_ALTERA_AVALON_PIO_DATA(PIO_0_BASE,1<<w);
		if (z < -200) {
			IOWR_ALTERA_AVALON_PIO_DATA(PIO_1_BASE,1);
		} else {
			IOWR_ALTERA_AVALON_PIO_DATA(PIO_1_BASE,0);
		}

		usleep(100000);
	}

	return 0;
}
