#include <assert.h>
#include <stdio.h>
#include <string.h>
#include <png.h>
#include <expat.h>
#include <tiffio.h>
#include <zlib.h>
int main(void){
 assert(!strcmp(png_get_libpng_ver(NULL),"1.6.59"));
 assert(!strcmp(XML_ExpatVersion(),"expat_2.11.0"));
 assert(strstr(TIFFGetVersion(),"4.7.2"));
 assert(!strcmp(zlibVersion(),"1.3.2"));
 XML_Parser parser=XML_ParserCreate(NULL); assert(parser);
 const char *text="<model><mesh><vertex x='31'/></mesh></model>";
 assert(XML_Parse(parser,text,strlen(text),1)==XML_STATUS_OK);XML_ParserFree(parser);
 png_image img={0}; img.version=PNG_IMAGE_VERSION;img.width=img.height=1;img.format=PNG_FORMAT_RGBA;
 unsigned char src[4]={29,126,203,255},out[4]={0},blob[2048];
 png_alloc_size_t len=sizeof(blob);
 assert(png_image_write_to_memory(&img,blob,&len,0,src,0,NULL));
 png_image_free(&img);
 png_image r={0}; r.version=PNG_IMAGE_VERSION;
 assert(png_image_begin_read_from_memory(&r,blob,len));r.format=PNG_FORMAT_RGBA;
 assert(png_image_finish_read(&r,NULL,out,0,NULL)); png_image_free(&r);
 assert(memcmp(src,out,4)==0);
 TIFF *a=TIFFOpen("/tmp/fixture.tif","w");assert(a);
 TIFFSetField(a,TIFFTAG_IMAGEWIDTH,1); TIFFSetField(a,TIFFTAG_IMAGELENGTH,1);
 TIFFSetField(a,TIFFTAG_SAMPLESPERPIXEL,1);TIFFSetField(a,TIFFTAG_BITSPERSAMPLE,8);
 TIFFSetField(a,TIFFTAG_PHOTOMETRIC,PHOTOMETRIC_MINISBLACK); TIFFSetField(a,TIFFTAG_COMPRESSION,COMPRESSION_ADOBE_DEFLATE);
 assert(TIFFWriteScanline(a,src,0,0)==1);TIFFClose(a);
 a=TIFFOpen("/tmp/fixture.tif","r");assert(a);out[0]=0;assert(TIFFReadScanline(a,out,0,0)==1);assert(out[0]==src[0]);TIFFClose(a);
 puts("PASS WebAssembly PNG 1.6.59 and TIFF 4.7.2 round trips, zlib 1.3.2 and Expat 2.11.0 XML parse");
 return 0;
}
