# Blok 1
Obie osoby z zespołu dodały swój plik start.sh do bloku 1, oraz otworzyły pull request na osobnych gałęziach do recenzji partnera.
Zostały również stworzone katalogi bloków, plik README.md oraz dziennik.md.
# Blok 2 
- Zapoznaliśmy się z narzędziem awk i grep oraz 
- Połączyliśmy maszynę wirtualną z serwerem WCSS oraz utorzyliśmy skrót do logowania się na serwer. Konieczność korzystania z superkomputera wynika z ogarniczeń w pamięci i mocy obliczenioej komputerów osobistych.
- Do utworzonego katalogu na serwerze bem wkleiliśmy ćwiczenie z bloku 1.
- W maszynie stworzyliśmy środowisko bioinfo_base i wyeksprtowany z tego środowiska plik przenieśliśmy do repozytorium.
- W zadaniu 2.3 wyodrębniliśmy 10 najdłuższych sekwencji, a w zadaniu kończącym listę 2 stworzyliśmy krótkie polecenie tworzące plik fasta z dostarczonego pliku csv.

# Blok 3 
Celem bloku było określenie pozycji sondy wobec genomu za pomoca narzędzia BLAST.
- Na początku pobraliśmy genom łubinu wąskolistnego z baz NCBI.
- Z pliku DArT_SNP.csv  wyodrębniliśmy informacje o polimorfizmach.
- Za pomocą programu BLAST wyszukaliśmy sekwencje identyczne do sond.
- Usunęliśmy dopasowania wielokrote oraz wyznaczyliśmy orientację nici.

# Blok 4
- utworzyliśmy środowisko vcf-env zawierające narzędzia gawk, samtools, bcftools i htslib.
- Rozbiliśmy opisy polimorfizmów z pliku DArT na osobne kolumny (pozycja w sondzie, allel referencyjny i alternatywny), połączyliśmy je z wynikami mapowania BLAST i wyliczyliśmy dokładną pozycję genomową każdego SNP z uwzględnieniem orientacji nici.
- Dla sond zmapowanych do nici minus zamieniliśmy allele na komplementarne względem nici referencyjnej genomu.
- Przekształciliśmy dwuwierszowe zapisy obecności alleli z macierzy DArT_SNP.csv na standardowe genotypy (0/0, 0/1, 1/1, ./.).
- Połączyliśmy tabelę wariantów z macierzą genotypów, posortowaliśmy całość według chromosomu i pozycji, zapisaliśmy plik final.vcf i skompresowaliśmy go programem bgzip do formy .gz.
- Przeprowadziliśmy pełną walidację wyniku bcftools oraz samtools, a cały proces jest w skrypcie do_vcf.sh oraz raporcie walidacja.md.

# Blok 5 
- Utworzyliśmy środowisko snakemake-env i przygotowaliśmy strukturę katalogu projekt.
- Przepisaliśmy pierwsze cztery etapy potoku do pliku Snakefile.
- Dodaliśmy plik konfiguracyjny config/config.yaml.
- Ustaliliśmy w zakładce Issues podział pozostałych reguł projektu zaliczeniowego.
- Wybraliśmy dwa rozszerzenia do projektu (9 i 10 - kompeesja do formatu gz oraz raport snakemake).
