export FC = flang

export FFLAGS = -O3 \
-mcpu=linxicore9100 \
-ffast-math \
-I../misc -I../tslib\
-fopenmp\
-funroll-loops \
-std=legacy \
-ffree-line-length-none \
-fomit-frame-pointer \
-ftree-vectorize\
-fomit-frame-pointer


export LDFLAGS = -O3 \
-mcpu=linxicore9100 \
-fopenmp
export RM = rm
export CC = clang -fopenmp
export CFLAGS = -O3
export LAPACK_LIBS = -llapack

all:
	(cd misc;	make -k all)
	(cd tslib;	make -k all)
	(cd Scooter;	make -k all)
	@echo " "
	@echo "***********************************"
	@echo "***** Sparc and Scooter built *****"
	@echo "***********************************"

install:
	(cd misc;	make -k all)
	(cd tslib;	make -k all)
	(cd Scooter;	make -k install)
	@echo " "
	@echo "***************************************"
	@echo "***** Sparc and Scooter built *****"
	@echo "***************************************"

clean:
	-rm -f bin/*.exe
	find . -name '*.dSYM' -exec rm -r {} +
	find . -name '*.png'  -exec rm -r {} +
	find . -name '*.eps'  -exec rm -r {} +
	find . -name '*.mod'  -exec rm -r {} +
	find . -name '*.grn'  -exec rm -r {} +
	find . -name '*.shd'  -exec rm -r {} +
	find . -name '*.shd.mat'  -exec rm -r {} +
	find . -name '*.prt'  -exec rm -r {} +
	(cd misc;	make -k -i clean)
	(cd tslib;	make -k -i clean)
	(cd Scooter;	make -k -i clean)
	

