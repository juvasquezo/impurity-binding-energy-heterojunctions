FC = gfortran
FFLAGS = -O2 -Wall
OCTAVE = octave --no-gui --quiet

SRCS = mod_constantes.f90 \
       mod_potencia_inv.f90 \
       mod_integrales.f90 \
       mod_minimizacion.f90 \
       mod_objetivo.f90 \
       Inicio.f90

TARGET = Inicio

all: $(TARGET)

$(TARGET): $(SRCS)
	$(FC) $(FFLAGS) $(SRCS) -o $(TARGET)

run: $(TARGET)
	./$(TARGET)
	$(OCTAVE) graficar_figuras.m
	$(OCTAVE) graficar_resumen_energia.m

clean:
	rm -f $(TARGET) *.o *.mod *.txt *.png
