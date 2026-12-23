#include "ch32fun.h"
#include <stdio.h>

#define SDA PC1
#define SCL PC2

#define SCK PC5
#define MOSI PC6
/* I'm not sure that DMA makes sense since you can only stream to one CS at a time.
 * For all 68 zones it might make more sense to stream 16-channel updates continuously
 * (perhaps have a dedicated state for cycling through the ring of CS pins) and then have
 * functions that index into those bytes. Could still be cool to do that in general but you
 * are going to be limited by the 10MHz of the CS GPIO - although the drivers are 20MHz max.
 *
 * For an MVP though you could just make a few arrays of {{cs, channel}, {cs, channel}} and 
 * iterate over those setting a single brightness, especially for the 1/6 decimation (we are
 * *not* calling it seximation; that just sounds dirty). Maybe have a second array for the 
 * outer ring and a third for the rear backlight.
 */

typedef struct pixel_t {
    uint8_t cs;
    uint8_t channel;
} Pixel;

#define U2 PD3
#define U3 PD4
#define U4 PD5
#define U5 PD6
#define U6 PD7
// ^^^ Note that you need to `minichlink -D` to use PD7 as GPIO rather than nRST

// defined clockwise from top
Pixel underglow[] = {{U6, 4}, {U6, 6}, {U6, 7}, {U6, 8}, {U6, 9}};

Pixel hours[] = {{U2, 0xF}, {U6, 3}, {U5, 0}, {U5, 0xF},
                {U6, 0}, {U4, 0}, {U4, 0xF}, {U6, 1}, 
                {U3, 0}, {U3, 0xF}, {U6, 2}, {U2, 0}};

Pixel petals[] = {{U5, 7}, // {U5, 9}, {U4, 7}, {U4, 9}, {U3, 7}, {U3, 9}, {U2, 7}, {U2, 9}, //innermost ring
                  {U4, 6}, {U3, 0xA},
                  {U2, 5}, {U5, 5}, {U4, 0xB},
                  {U2, 3}, {U3, 3}, {U4, 3}, {U5, 3},
//                  {U3, 0xC}, {U2, 3}, {U2, 0xC}, {U5, 3}, {U5, 0xC}, {U4, 3}, {U4, 0xC}, {U3, 3},
                  //{U2, 0xE}, {U5, 2}, {U5, 0xE}, {U4, 2}, {U4, 0xE}, {U3, 2}, {U3, 0xE}, {U2, 2},
};

                  
// //note that you need to `minichlink -D` to make PD7 work
uint32_t cs_pins[]  = {PD3, PD4, PD5, PD6, PD7};
uint32_t channels[] = {16,  16,  16,  16,  9};

#define SPI_PACKET(ADDR, DATA) (((ADDR & 0xFF) << 8) | (DATA & 0xFF))

//shifts out the contents of `packet`, MSB-first
void send_spi(uint32_t cs, uint16_t packet)
{
    funDigitalWrite(cs, FUN_LOW);

    for (int i=0; i<16; ++i)
    {
        funDigitalWrite(MOSI, packet & 0x8000);
        packet <<= 1;
        funDigitalWrite(SCK, FUN_HIGH);
        funDigitalWrite(SCK, FUN_LOW);
    }

    funDigitalWrite(cs, FUN_HIGH);
    funDigitalWrite(SCK, FUN_LOW);
}

void send_packet(uint32_t cs, uint8_t channel, uint8_t brightness)
{
    send_spi(cs, (uint16_t) ((( (uint16_t) channel) << 8) | brightness));
}

int main()
{
	SystemInit();
    funGpioInitAll();

    funPinMode(SCK, (GPIO_Speed_10MHz | GPIO_CNF_OUT_PP));
    funPinMode(MOSI, (GPIO_Speed_10MHz | GPIO_CNF_OUT_PP));

    funDigitalWrite(SCK, FUN_LOW);
    funDigitalWrite(MOSI, FUN_LOW);

    for (int i=0; i<5; ++i)
    {
        funPinMode(cs_pins[i], (GPIO_Speed_10MHz | GPIO_CNF_OUT_PP));
        funDigitalWrite(cs_pins[i], FUN_HIGH);

        //shut off LEDs
        if (i < 4)
            send_spi(cs_pins[i], SPI_PACKET(0xF0, 0)); // D0:15 broadcast
        else
            for (int j=0; j<channels[i]; ++j)
                send_spi(cs_pins[i], SPI_PACKET(j, 0));
    }

//    Delay_Ms(100);

    uint8_t bright = 12;

    for (int i=0; i < (sizeof(hours)/sizeof(Pixel)); ++i)
        send_packet(hours[i].cs, hours[i].channel, bright);

    for (int i=0; i < (sizeof(petals)/sizeof(Pixel)); ++i)
        send_packet(petals[i].cs, petals[i].channel, bright);

//    for (int i=0; i<5; ++i)
//    {
//        for (int j=0; j<channels[i]; j+=6)
//        {
//            if (1)
//            {
//                if ((j == 8) && (i != 4)) // channel 8 lost a wire and has one LED
//                    send_spi(cs_pins[i], SPI_PACKET(j, bright/2));
//                else
//                    send_spi(cs_pins[i], SPI_PACKET(j, bright));
//                Delay_Ms(90);
//            }
//        }
//    }
//
//    for (int i=4; i<9; ++i)
//        send_spi(cs_pins[4], SPI_PACKET(i, 1));

//
//    uint8_t pixel = 0;

    while (1)
    {
        for (int j=0; j<3; ++j)
            for (int i=0; i<(sizeof(underglow)/sizeof(Pixel)); ++i)
                send_packet(underglow[i].cs, underglow[i].channel, j != 2);
        
//        for (int i=4; i<9; ++i)
//            send_spi(cs_pins[4], SPI_PACKET(i, 1));
//        for (int i=4; i<9; ++i)
//            send_spi(cs_pins[4], SPI_PACKET(i, 1));
//        for (int i=4; i<9; ++i)
//            send_spi(cs_pins[4], SPI_PACKET(i, 0));
//        for (int i=0; i<channels[4]; ++i)
//        {
//            send_spi(cs_pins[4], SPI_PACKET((i+channels[i]-1)%channels[i], 0));
//            send_spi(cs_pins[4], SPI_PACKET(i, bright));
//            Delay_Ms(10);
//        }
//        for (int i=0; i<4; ++i)
//            for (int j=channels[i]; j>=0; --j)
//            {
////                send_spi(cs_pins[i], SPI_PACKET((j+channels[i]-1)%channels[i], 0));
//                send_spi(cs_pins[i], SPI_PACKET(j, bright));
//                Delay_Ms(50);
//                send_spi(cs_pins[i], SPI_PACKET(j, 0));
//            }
    }
}

