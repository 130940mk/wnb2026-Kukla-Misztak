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
Do uruchomienia potoku potrzebne są dwa pliki:
### Dane genotypowania DArTseq: `data/dart/DArT_SNP.csv`
Źródło: serwer ui.wcss.pl.
### Genom referencyjny: `data/ref/genome.fa`
**Polecenia pobrania**

```bash
# 1. numer biopróbki powiązanej ze złożeniem (środowisko biopython-env)
./find_biosample.py                  # lista złożeń
./find_biosample.py ASSEMBLY_UID     # zapisuje bio_ids.txt

# 2. pobranie genomu (środowisko edirect-env)
./get_genome.sh bio_ids.txt

# 3. rozpakowanie i umieszczenie w strukturze projektu
gunzip -c GCA_*_genomic.fna.gz > genome.fa
mv genome.fa data/ref/
```
## Instrukcja uruchomienia
Wymagania: Linux (lub maszyna wirtualna z kursu), `mamba` albo `conda`, połączenie z internetem (pierwsze uruchomienie pobiera środowiska).

1. **Sklonuj repozytorium:**
   ```bash
   git clone git@github.com:NAZWA/wnb2026-nazwisko1-nazwisko2.git
   cd wnb2026-nazwisko1-nazwisko2/projekt
   ```
2. **Zainstaluj Snakemake:**
   ```bash
   mamba env create -f snakemake-env.yml
   mamba activate snakemake-env
   ```
3. **Umieść dane wejściowe**:
   - `data/dart/DArT_SNP.csv`
   - `data/ref/genome.fa` (genom, numer złożenia i polecenia pobrania: patrz punkt 2).
4. **Sprawdź plan (nic się nie liczy):**
   ```bash
   snakemake -n -p
   ```
5. **Uruchom potok:**
   ```bash
   snakemake --use-conda -c 4
   ```
6. **Wynik:** `results/04_vcf/final.vcf` (oraz `final.vcf.gz` z indeksem) i raporty w `raport/`.
7. **Raport Snakemake**
   ```bash
   snakemake --report raport/report.html
   ```
## Schemat potoku 
Graf reguł znajduje się w raport/reguly.png

## Liczby na etapach
Pełne zestawienie generowane przez potok: raport/statystyki.md
## Wyniki walidacji
Pełny raport generowany przez potok: raport/walidacja.md
## Opis roszerzenia
Wybrane rozszerzenia to kompresja pliku vcf do gz oraz raport Snakemake. Finałowy plik vcf jest dodatkowo kompresowany do formatu gz, w celu zmniejszenia jego rozmiaru oraz usprawnienia działania bcftools, która zakłada skompresowanie oraz zindeksowanie plików VCF. PLik gz jest też wygodniejszy do przechowywania w repozytorium. Raport umożliwia osobie spoza zespołu zobaczyć, co i w jakiej kolejności zostało policzone, bez czytania kodu.

## Decyzje analityczne
### Progi filtrowania trafień BLAST
- **`min_pident` = 96 i `min_aln_len` = 68** (sonda ma 69 nt). Dopuszczamy najwyżej dwie niezgodności na 69 pozycji i wymagamy, żeby dopasowanie obejmowało prawie całą sondę.
- **Dlaczego:** Wymagamy, żeby dopasowanie obejmowało prawie całą sondę, bo pozycja SNP w genomie jest liczona od początku dopasowania. Przy częściowym dopasowaniu wynik byłby przesunięty lub dotyczyłby innego miejsca w genomie.
- **Skutek:** z [2008] sond zostaje [1543] z wiarygodnym dopasowaniem. 
- `evalue` = 1e-10 odrzuca dopasowania przypadkowe, a dla tak krótkich sond i tak dominuje kryterium identyczności i długości.

## Podział pracy w zespole
### Reguły: genotypy, zlacz_genotypy, sortuj, zapisz_vcf - Emilia Misztak
### Reguły: filtered, mlti_matching, thread_orientation, SNP_column_break, table_merge, genome_position, variant_table, allel_corection - Michał Kukla
