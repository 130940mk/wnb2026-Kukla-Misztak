#!/usr/bin/env bash
set -euo pipefail

VCF="$1"
GENOME="$2"
PROBES_FA="$3"
BLAST_RAW="$4"
BLAST_FILTERED="$5"
BLAST_BEST="$6"
STAT_MD="$7"
WAL_MD="$8"
MIN_CONS="$9"

mkdir -p "$(dirname "$STAT_MD")" "$(dirname "$WAL_MD")"

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

# --- 1. Statystyki na poszczególnych etapach ---
N_PROBES=$(grep -c '^>' "$PROBES_FA")
N_BLAST_HITS=$(cut -f1 "$BLAST_RAW" | sort -u | wc -l)
N_FILT_ROWS=$(wc -l < "$BLAST_FILTERED")
N_FILT_PROBES=$(cut -f1 "$BLAST_FILTERED" | sort -u | wc -l)
N_BEST=$(wc -l < "$BLAST_BEST")
N_VCF=$(grep -vc '^#' "$VCF")
STRAND_COUNTS=$(grep -v '^#' "$VCF" | cut -f8 | sort | uniq -c | awk '{print "- **" $2 "**: " $1}')

cat <<EOF > "$STAT_MD"
# Statystyki potoku DArT → VCF

## Liczba markerów na kolejnych etapach

| Etap analizy | Liczba |
| :--- | :---: |
| Sondy wejściowe (\`probes.fa\`) | ${N_PROBES} |
| Unikalne sondy z trafieniem (\`blast_raw.tsv\`) | ${N_BLAST_HITS} |
| Wiersze trafień po filtrze (\`blast_filtered.tsv\`) | ${N_FILT_ROWS} |
| Unikalne sondy po filtrze | ${N_FILT_PROBES} |
| Markery po wyborze najlepszego (\`blast_best.tsv\`) | ${N_BEST} |
| Warianty w pliku końcowym (\`final.vcf\`) | ${N_VCF} |

## Rozkład orientacji nici w \`final.vcf\`

${STRAND_COUNTS}
EOF

# --- 2. Walidacja VCF i spójności z genomem ---
N_META_HEADERS=$(grep -c '^##' "$VCF")
COLS_PER_ROW=$(awk -F'\t' '!/^#/ { print NF }' "$VCF" | sort -u | paste -sd ", " -)
DUP_IDS=$(grep -v '^#' "$VCF" | cut -f3 | sort | uniq -d | wc -l)
GT_DIST=$(grep -v '^#' "$VCF" | cut -f10- | tr '\t' '\n' | sort | uniq -c | awk '{print "`"$2"` ("$1")"}' | paste -sd ", " -)

bcftools view "$VCF" > /dev/null
BCFTOOLS_STATS=$(bcftools stats "$VCF" | grep -E '^(SN|TSTV)' | head -n 15)

samtools faidx "$GENOME"
grep -v '^#' "$VCF" | awk -F'\t' '{ print $1":"$2"-"$2 }' > "$TMPDIR/regiony.txt"
samtools faidx -r "$TMPDIR/regiony.txt" "$GENOME" | grep -v '^>' > "$TMPDIR/zasady.txt"

GENOME_CHECK=$(paste <(grep -v '^#' "$VCF" | cut -f1-5) "$TMPDIR/zasady.txt" \
  | awk -F'\t' -v min_c="$MIN_CONS" '
    {
      g = toupper($6); r = toupper($4); a = toupper($5)
      if (g == r) eq_ref++
      else if (g == a) eq_alt++
      else poza++
    }
    END {
      eq_ref += 0; eq_alt += 0; poza += 0
      n = eq_ref + eq_alt + poza
      pct = (n > 0) ? 100 * (eq_ref + eq_alt) / n : 0
      printf "| Kategoria | Liczba |\n| :--- | :---: |\n"
      printf "| genom = DArT REF | %d |\n", eq_ref
      printf "| genom = DArT ALT | %d |\n", eq_alt
      printf "| poza {REF, ALT} | %d |\n", poza
      printf "| **spójnych (REF lub ALT)** | **%.1f%%** (próg: %.1f%%) |\n", pct, min_c
      if (pct < min_c) exit 1
    }')

cat <<EOF > "$WAL_MD"
# Walidacja \`final.vcf\`

## 1. Kontrole podstawowe (15.1)

| Kontrola | Wynik |
| :--- | :---: |
| Liczba wierszy nagłówkowych (\`##\`) | ${N_META_HEADERS} |
| Liczba wariantów | ${N_VCF} |
| Liczba kolumn w wierszach danych | ${COLS_PER_ROW} |
| Duplikaty ID markerów | ${DUP_IDS} |

- **Rozkład genotypów:** ${GT_DIST}

## 2. Kontrola narzędziem \`bcftools\` (15.2)

- **Status \`bcftools view\`:** OK (plik poprawny formalnie)

\`\`\`text
${BCFTOOLS_STATS}
\`\`\`

## 3. Spójność z genomem referencyjnym (15.3)

${GENOME_CHECK}
EOF
