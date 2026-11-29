## Opis projektu
Projekt ma za zadanie otworzyć w jednym potoku analitycznym wszystkie polecenia dotyczące genomu łupinu wąskolistnego wykonywane w blokach 2-5:
- ekstrakcja sekwencji z pliku dart do pliku fasta
- ekstrakcja opisów SNP
- stworzenie bazy blast z pobranych z NCBI sekwencji dla łubinu wąskolistnego 
- mapowanie sond 
- odfiltrowanie słabych trafień i wybór najlepiej dopasowanych sond
- określenie orientacji nici
- określenie lokalizacji SNP w genomach
- ustalenie komplementarności alleli na nici -
- przekształcenie zapisu z macierzy DArt na genotypy
- złączenie tabeli współrzędnych i tabeli wariantów z tabelą genotypów próbek
- sortowanie danych względem nazwy chromosomu lub scaffoldu
- zapis danych do pliku vcf
- walidacja i raport
## Dane wejściowe

## Instrukcja uruchomienia

## Schemat potoku 

## Liczby ba etapach

## Wyniki walidacji

## Opis roszerzenia
Wybrane rozszerzenia to kompresja pliku vcf do gz oraz raport Snakemake. Finałowy plik vcf jest dodatkowo kompresowany do formatu gz, w celu zmniejszenia jego rozmiaru oraz usprawnienia działania bcftools, która zakłada skompresowanie oraz zindeksowanie plików VCF. PLik gz jest też wygodniejszy do przechowywania w repozytorium. Raport umożliwia osobie spoza zespołu zobaczyć, co i w jakiej kolejności zostało policzone, bez czytania kodu.

## Decyzje analityczne

## Podział pracy w zespole
### Reguły: genotypy, zlacz_genotypy, sortuj, zapisz_vcf - Emilia Misztak
### Reguły: 
