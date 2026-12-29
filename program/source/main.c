#include <stdio.h>
#include <stdlib.h>
#include <gccore.h>
#include <wiiuse/wpad.h>

static void *xfb = NULL;
static GXRModeObj *rmode = NULL;

int main(void)
{
	u32 frames = 0;

	VIDEO_Init();

	rmode = &TVPal576IntDfScale;
	xfb = MEM_K0_TO_K1(SYS_AllocateFramebuffer(rmode));

	console_init(xfb, 20, 20, rmode->fbWidth, rmode->xfbHeight,
		rmode->fbWidth * VI_DISPLAY_PIX_SZ);

	VIDEO_Configure(rmode);
	VIDEO_SetNextFramebuffer(xfb);
	VIDEO_SetBlack(FALSE);
	VIDEO_Flush();
	VIDEO_WaitVSync();
	if (rmode->viTVMode & VI_NON_INTERLACE)
		VIDEO_WaitVSync();

	printf("\x1b[2;0HKONCEPTBEVIS.WBFS\n");
	printf("TRIN 1: VIDEO OK\n");
	printf("TRIN 2: WPAD VENTER\n");
	VIDEO_WaitVSync();

	WPAD_Init();

	printf("\x1b[4;0HTRIN 2: WPAD OK    \n");
	printf("\x1b[5;0HPAL 50 HZ - WBFS START ER OK\n");
	printf("Den stokastiske symbolsyntetisator\n");
	printf("\x1b[8;0HTryk HOME for at afslutte\n");
	VIDEO_WaitVSync();

	while (SYS_MainLoop()) {
		WPAD_ScanPads();
		u32 pressed = WPAD_ButtonsDown(0);

		if (pressed & WPAD_BUTTON_HOME)
			exit(0);

		if ((frames % 50) == 0)
			printf("\x1b[10;0HSekunder: %lu   \n",
				(unsigned long)(frames / 50));

		frames++;
		VIDEO_WaitVSync();
	}

	return 0;
}
