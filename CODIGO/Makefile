FC = gfortran
FFLAGS = -O2 -Wall
TARGET = simulador

OBJS = mod_constantes.o Potencia_inversa.o main.o

all: $(TARGET)

$(TARGET): $(OBJS)
	$(FC) $(FFLAGS) -o $(TARGET) $(OBJS)

# Dependencias de módulos (Fortran exige este orden)
mod_constantes.o: mod_constantes.f90
	$(FC) $(FFLAGS) -c mod_constantes.f90

Potencia_inversa.o: Potencia_inversa.f90 mod_constantes.o
	$(FC) $(FFLAGS) -c Potencia_inversa.f90

main.o: main.f90 mod_constantes.o Potencia_inversa.o
	$(FC) $(FFLAGS) -c main.f90

# Compila y ejecuta con un solo comando: make run
run: $(TARGET)
	./$(TARGET)

# Limpia archivos temporales
clean:
	rm -f *.o *.mod $(TARGET)