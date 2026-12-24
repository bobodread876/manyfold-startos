#include <assert.h>
#include <stdio.h>
#include <hdf5.h>
#include <hdf5_hl.h>
int main(void) {
    unsigned a,b,c,flags;
    assert(H5get_libversion(&a,&b,&c)>=0 && a==2 && b==3 && c==1);
    assert(H5Zfilter_avail(H5Z_FILTER_DEFLATE)>0);
    assert(H5Zget_filter_info(H5Z_FILTER_DEFLATE,&flags)>=0);
    assert(flags & H5Z_FILTER_CONFIG_ENCODE_ENABLED);
    assert(flags & H5Z_FILTER_CONFIG_DECODE_ENABLED);
    const char *path="/tmp/fixture.h5";
    const hsize_t count=3;
    int values[3]={1,3,5},out[3]={0};
    hid_t file=H5Fcreate(path,H5F_ACC_TRUNC,H5P_DEFAULT,H5P_DEFAULT);
    assert(file>=0);
    hid_t plist=H5Pcreate(H5P_DATASET_CREATE);
    assert(plist>=0);
    assert(H5Pset_chunk(plist,1,&count)>=0 && H5Pset_deflate(plist,6)>=0);
    hid_t dims=H5Screate_simple(1,&count,NULL);
    assert(dims>=0);
    hid_t data=H5Dcreate2(file,"fixture",H5T_NATIVE_INT,dims,H5P_DEFAULT,plist,H5P_DEFAULT);
    assert(data>=0);
    assert(H5Dwrite(data,H5T_NATIVE_INT,H5S_ALL,H5S_ALL,H5P_DEFAULT,values)>=0);
    assert(H5Dclose(data)>=0 && H5Sclose(dims)>=0 && H5Pclose(plist)>=0);
    assert(H5Fclose(file)>=0);
    file=H5Fopen(path,H5F_ACC_RDONLY,H5P_DEFAULT);
    assert(file>=0);
    assert(H5LTread_dataset_int(file,"fixture",out)>=0);
    assert(out[0]==1 && out[1]==3 && out[2]==5);
    assert(H5Fclose(file)>=0);
    puts("PASS WebAssembly HDF5 2.3.1 compressed dataset round trip");
    return 0;
}
