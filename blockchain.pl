#!/usr/bin/perl
use strict;
use warnings;
use Digest::SHA qw(sha256_hex);
use POSIX       qw(strftime);

# -----------------------------------------------
# Crear un bloque con sus campos y su hash SHA-256
# -----------------------------------------------
sub crear_bloque {
    my ($indice, $datos, $hash_anterior) = @_;
    my $timestamp = strftime("%Y-%m-%d %H:%M:%S", localtime);
    my $contenido = "$indice|$timestamp|$datos|$hash_anterior";
    my $hash      = sha256_hex($contenido);

    return {
        indice        => $indice,
        timestamp     => $timestamp,
        datos         => $datos,
        hash_anterior => $hash_anterior,
        hash          => $hash,
    };
}

# -----------------------------------------------
# Validar que los hashes de la cadena sean correctos
# -----------------------------------------------
sub es_cadena_valida {
    my @cadena = @_;
    for my $i (1 .. $#cadena) {
        my $actual   = $cadena[$i];
        my $anterior = $cadena[$i - 1];

        # El hash_anterior debe coincidir con el hash del bloque previo
        return 0 if $actual->{hash_anterior} ne $anterior->{hash};

        # Recalcular el hash y comparar
        my $contenido = "$actual->{indice}|$actual->{timestamp}|"
                      . "$actual->{datos}|$actual->{hash_anterior}";
        return 0 if $actual->{hash} ne sha256_hex($contenido);
    }
    return 1;
}

# -----------------------------------------------
# Mostrar un bloque de forma legible
# -----------------------------------------------
sub mostrar_bloque {
    my $b = shift;
    print "=" x 60 . "\n";
    printf "  Bloque #%d\n",         $b->{indice};
    printf "  Fecha/Hora   : %s\n",  $b->{timestamp};
    printf "  Datos        : %s\n",  $b->{datos};
    printf "  Hash ant.    : %.20s...\n", $b->{hash_anterior};
    printf "  Hash propio  : %.20s...\n", $b->{hash};
    print "=" x 60 . "\n\n";
}

# ============================================================
#  BLOCKCHAIN: TRAZABILIDAD DE CAFE - GUATEMALA
# ============================================================
print "\n*** Blockchain - Trazabilidad de Cafe Guatemalteco ***\n\n";

# Bloque genesis (el primero, sin bloque anterior)
my $genesis    = crear_bloque(0, "GENESIS: Inicio de cadena", "0" x 64);
my @blockchain = ($genesis);

# Etapas reales de la cadena de suministro del cafe
my @etapas = (
    "COSECHA    | Actor: Coop. San Pedro     | Lugar: Huehuetenango | Altura: 1800 msnm | Variedad: Bourbon",
    "BENEFICIO  | Actor: Beneficio La Union  | Lugar: Antigua       | Proceso: Lavado   | Humedad: 11%",
    "CALIDAD    | Actor: Anacafe             | Lugar: Cdad. Guatemala| Resultado: SHB",
    "EXPORTACION| Actor: Exportadora Maya    | Puerto: Sto. Tomas   | Destino: Hamburgo, Alemania",
    "TOSTADO    | Actor: RoestKaffee GmbH    | Lugar: Hamburgo      | Perfil: Medio",
);

# Agregar cada etapa como un nuevo bloque encadenado
for my $i (0 .. $#etapas) {
    my $nuevo = crear_bloque($i + 1, $etapas[$i], $blockchain[-1]{hash});
    push @blockchain, $nuevo;
}

# Mostrar la cadena completa
print "--- CADENA COMPLETA ---\n\n";
mostrar_bloque($_) for @blockchain;

# Validar integridad
if (es_cadena_valida(@blockchain)) {
    print "[OK] La cadena es VALIDA - datos integros\n\n";
} else {
    print "[!!] La cadena NO es valida\n\n";
}

# ============================================================
#  DEMO: Simular manipulacion de datos
# ============================================================
print "--- Simulando manipulacion del Bloque #2 ---\n";
print "    (un actor malo cambia el lugar de procesamiento)\n\n";

$blockchain[2]{datos} = "BENEFICIO | DATOS FALSIFICADOS | Lugar: Desconocido";

if (es_cadena_valida(@blockchain)) {
    print "[OK] La cadena es valida (esto no deberia pasar)\n\n";
} else {
    print "[!!] ALERTA: Manipulacion detectada - la cadena NO es valida!\n\n";
    print "     -> En una blockchain real, todos los nodos rechazarian\n";
    print "        este bloque modificado.\n\n";
}