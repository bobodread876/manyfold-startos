#include <netcdf.h>
#include <stdio.h>
#include <string.h>
#include <dlfcn.h>
#define OK(f) do{int status=(f); if(status!=NC_NOERR){fprintf(stderr,"line %d %s\n",__LINE__,nc_strerror(status));return 2;}}while(0)
int main(){
 const char *v=nc_inq_libvers();
 if(strncmp(v,"4.10.1 ",7))return 7;
 printf("linked %s\n",v);
 void *vtk=dlopen("libvtkIONetCDF-9.5.so.1",RTLD_NOW|RTLD_LOCAL);
 if(!vtk){fprintf(stderr,"%s\n",dlerror());return 8;}
 if(dlsym(vtk,"nc_open")!=dlsym(RTLD_DEFAULT,"nc_open"))return 9;
 int modes[]={0,NC_64BIT_DATA,NC_NETCDF4};
 int vals[]={12,29,40,52},out[4];
 for(int i=0;i<3;i++){
  int n,d,w;int fmt;
  OK(nc_create("/tmp/example.nc",NC_CLOBBER|modes[i],&n));
  OK(nc_def_dim(n,"x",4,&d));OK(nc_def_var(n,"z",NC_INT,1,&d,&w));
  if(modes[i]==NC_NETCDF4){OK(nc_def_var_deflate(n,w,1,1,3));}
  OK(nc_enddef(n));OK(nc_put_var_int(n,w,vals));OK(nc_close(n));
  memset(out,0,sizeof(out));
  OK(nc_open("/tmp/example.nc",NC_NOWRITE,&n));OK(nc_inq_format(n,&fmt));
  OK(nc_inq_varid(n,"z",&w));OK(nc_get_var_int(n,w,out));OK(nc_close(n));
  if(memcmp(out,vals,sizeof(vals)))return 4;
  printf("PASS round-trip format %d\n",fmt);
 }
 puts("PASS VTK resolves nc_open in replacement");
 return 0;
}
