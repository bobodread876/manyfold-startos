#include <vtkCellArray.h>
#include <vtkHDFReader.h>
#include <vtkHDFWriter.h>
#include <vtkNew.h>
#include <vtkPolyData.h>
#include <vtkPoints.h>
#include <vtkDataSet.h>
#include <Alembic/Abc/All.h>
#include <Alembic/AbcCoreHDF5/All.h>
#include <hdf5.h>
#include <cstdio>
int main(){
    unsigned a,b,c;
    if(H5get_libversion(&a,&b,&c)<0 || a!=2 || b!=3 || c!=1) return 1;
    using namespace Alembic;
    {
        Abc::OArchive out(AbcCoreHDF5::WriteArchive(),"/tmp/mf.abc");
        Abc::OObject part(out.getTop(),"Part");
    }
    {
        Abc::IArchive in(AbcCoreHDF5::ReadArchive(),"/tmp/mf.abc");
        if(!in.valid() || in.getTop().getNumChildren()!=1 || in.getTop().getChild(0).getName()!="Part") return 2;
    }
    puts("PASS Alembic HDF5 archive");
    vtkNew<vtkPoints> points;
    points->InsertNextPoint(0,0,0);points->InsertNextPoint(0,1,0);points->InsertNextPoint(1,0,0);
    vtkNew<vtkCellArray> cells;
    vtkIdType ids[]={0,1,2}; cells->InsertNextCell(3,ids);
    vtkNew<vtkPolyData> data;
    data->SetPoints(points);data->SetPolys(cells);
    vtkNew<vtkHDFWriter> writer;
    writer->SetInputData(data);writer->SetFileName("/tmp/test.vtkhdf");
    if(!writer->Write())return 3;
    vtkNew<vtkHDFReader> reader;
    if(!reader->CanReadFile("/tmp/test.vtkhdf")) return 4;
    reader->SetFileName("/tmp/test.vtkhdf");reader->Update();
    auto *mesh=reader->GetOutputAsDataSet();
    if(!mesh||mesh->GetNumberOfCells()!=1||mesh->GetNumberOfPoints()!=3)return 5;
    puts("PASS VTK mesh round trip");
}
