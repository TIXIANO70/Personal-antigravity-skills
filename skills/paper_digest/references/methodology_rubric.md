# 📊 Rúbrica de Evaluación Metodológica — paper_digest

Esta rúbrica establece los criterios para evaluar críticamente la solidez científica de cualquier estudio o paper antes de compilarlo a la vault.

---

## 1. Clasificación del Diseño Experimental

| Nivel de Evidencia | Tipo de Diseño | Características Clave |
| :--- | :--- | :--- |
| **Nivel 1 (Máximo)** | Meta-análisis / Revisión Sistemática | Búsqueda exhaustiva en múltiples bases, protocolo PRISMA/Cochrane, evaluación de heterogeneidad ($I^2$), análisis de sesgo de publicación (funnel plot). |
| **Nivel 2 (Alto)** | Ensayo Clínico Aleatorizado (RCT) / Crossover contrabalanceado | Aleatorización, grupo control/placebo, cegamiento (simple/doble), balanceo de orden en diseños intra-sujetos (*within-subjects*). |
| **Nivel 3 (Moderado)** | Estudio Cuasi-Experimental / Cohorte Prospectiva | Grupos comparativos sin aleatorización completa, seguimiento temporal estructurado, control estadístico de covariables. |
| **Nivel 4 (Observacional)** | Caso-Control / Transversal (*Cross-sectional*) | Medición en un solo punto temporal, correlación sin causalidad demostrada, alta susceptibilidad a factores confusores (*confounders*). |
| **Nivel 5 (Preliminar)** | Caso de Estudio / Serie de Casos / Preprint no revisado | $n$ muy reducido ($1 \le n \le 5$), sin grupo control, reportes preliminares sin arbitraje por pares formal. |

---

## 2. Evaluación de Muestra y Potencia Estadística ($n$ & Power)

- **Cálculo de Potencia (*A priori Power Analysis*):** Verificar si los autores justificaron el tamaño muestral usando herramientas como G*Power con parámetros explícitos ($\alpha$, $1-\beta$, tamaño de efecto esperado).
- **Adecuación de Muestra:**
  - **Fisiología / Biomecánica (sEMG, cinemática):** $n \ge 20-30$ para diseños entre-grupos; $n \ge 12-15$ para diseños intra-sujetos con medidas repetidas de alta precisión.
  - **Ciencias de la Computación / ML:** Evaluación sobre benchmarks estándar con splits de validación reproducibles y múltiples semillas aleatorias (*random seeds*).
  - **Muestras limitadas:** Indicar si la población se limita a un solo sexo, rango etario estrecho o atletas de élite (afectando la generalizabilidad).

---

## 3. Rigor Estadístico y Reporte de Efectos

1. **Significancia vs Magnitud:**
   - La presencia de $p < 0.05$ por sí sola es insuficiente. El estudio DEBE reportar **tamaños de efecto** (Cohen's $d$, Hedges' $g$, $\eta_p^2$, $r$, OR / RR) e **intervalos de confianza (IC 95%)**.
2. **Interpretación de Tamaños de Efecto (Cohen's $d$):**
   - $d < 0.20$: Efecto trivial / despreciable.
   - $0.20 \le d < 0.50$: Efecto pequeño.
   - $0.50 \le d < 0.80$: Efecto moderado.
   - $d \ge 0.80$: Efecto grande ($d > 1.20$: efecto muy grande).
3. **Control de Error Tipo I:**
   - En comparaciones múltiples, verificar si se aplicaron correcciones estadísticas (Bonferroni, Holm-Bonferroni, Benjamini-Hochberg / FDR).

---

## 4. Detección de Sesgos y Limitaciones

- **Sesgo de Selección:** Criterios de inclusión/exclusión ambiguos, tasa alta de abandono (*dropout rate*) sin análisis por intención de tratar (*ITT*).
- **Sesgo de Medición / Instrumentación:** Calibración deficiente de sensores (ej. electrodos sEMG sin preparación de piel previa o sin normalización a MVIC), falta de estandarización en rangos articulares.
- **Conflicto de Intereses (COI):** Financiamiento por parte de fabricantes de suplementos, dispositivos o empresas con interés comercial directo en el resultado.

---

## 5. Matriz del Score de Confianza Global

| Score | Criterios Mínimos |
| :--- | :--- |
| **🟢 Alto (High Confidence)** | • Diseño Nivel 1 o Nivel 2 con aleatorización/balanceo riguroso.<br>• Potencia estadística adecuada ($n$ justificado).<br>• Reporte transparente de effect sizes ($d/\eta^2$) e IC 95%.<br>• Publicado en revista internacional indexada (JCR Q1/Q2) con revisión por pares.<br>• Sin conflictos de interés no mitigados. |
| **🟡 Medio (Moderate Confidence)** | • Diseño Nivel 2 o 3 con muestra moderada pero sin cálculo formal de poder.<br>• $p$-values reportados pero con tamaños de efecto incompletos o sin corrección de comparaciones múltiples.<br>• Limitaciones reconocidas por los autores que restringen la generalización.<br>• Revisión por pares confirmada. |
| **🔴 Bajo (Low Confidence / Preliminary)** | • Diseño Nivel 4 o 5, preprint sin arbitraje o estudio con alto riesgo de sesgo.<br>• Muestra insuficiente ($n < 10$) o alta tasa de deserción no analizada.<br>• Conclusiones sobredimensionadas que no se desprenden directamente de los datos estadísticos.<br>• Posible conflicto de interés comercial no declarado. |
