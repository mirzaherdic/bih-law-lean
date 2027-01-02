import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2454, cross-check (MH-2278)

Second formalization, written without reading `BihLaw.Findings.Bih2454` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2278 and the texts in `corpus/`.

**The texts.**

* USK agreement 15/24 čl. 1: "Ovim Sporazumom utvrđuje se visina osnovice za obračun plaće policijskih službenika Uprave policije
  Ministarstva unutrašnjih poslova u iznosu od 385,00 KM". Čl. 2: it "primjenjivat će se za obračun plaće policijskih službenika od
  1. 4. 2024. godine do 31. 12. 2024. godine".
* USK decision 13/24 čl. II: the coefficient by rank, 2,70 to 6,95. USK police law čl. 86 tač. a: the basic salary is that base times that
  coefficient; tač. b adds the years of service to the salary, not to the basic salary.
* USK collective agreement 13/24 čl. 27 st. 3, 4: where the product is below 70 % of the average net salary, 70 % is paid.
* FBiH law 45/10 čl. 33 st. 1: "Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da osnovna
  plaća za ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou."
* FBiH law čl. 6 st. 1: the federal basic salary is the base times the coefficient of čl. 9 and the increase for years of service (čl. 7
  st. 3: 0,5 % for a full year, at most 20 %); st. 3, 4: at least 70 % of the average net salary. Federal agreement 8/24 čl. 1, 2: 425,00 KM
  from 1 January 2024.

**Readings.**

* The cap compares the canton's 'osnovna plaća' with the federal 'plaća'. The norm takes the wide sum, which favours no conflict: basic
  salary, years of service and the special supplement of the post ('do 30 %', čl. 10 st. 1, set by the risk of 'određenim radnim mjestima',
  st. 3). Pay for overtime, night work and holidays belongs to a person's month, not to a post, and is left out. `conflict_narrow` takes the
  narrow reading, basic salary against basic salary.
* The pay of a post follows the rank (čl. 7 st. 1, 31 st. 2; USK law čl. 84 st. 2). The situations are posts that exist at both levels with
  the same rank ('ista radna mjesta'); merely similar posts are left out for both norms.
* The cap is a limit on the result, the basic salary. That the sentence opens with the coefficients does not confine it to them: the same
  coefficients as the federal ones keep it with a base of up to 382,50 KM (`base_382_50_keeps_both`).
  Added after the comparison: the first module takes as an open term whether the cap reaches an agreement on the base. The text does not
  decide it, so this module's theorems hold on the reading that it does.
* Both salaries are net and for full working time (FBiH čl. 6 st. 2, 3; USK collective agreement čl. 27 st. 2, 3).
* USK police law čl. 97 st. 2 (the most favourable right) names that law, the collective agreement and the Zakon o radu, not the federal
  pay law, and stands in the canton's own law: it is no clause by which the federal cap gives way.
-/

namespace BihLaw.Findings.Bih2454CrossCheck

open BihLaw

/-- Sporazum o visini osnovice, Službeni glasnik USK 15/24; an agreement, recorded as a bylaw. -/
def usk : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw
    act := "Sporazum o visini osnovice za obračun plaće policijskih službenika Uprave policije Ministarstva unutrašnjih poslova"
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/24", article := "čl. 1, 2" }

/-- Kolektivni ugovor, Službeni glasnik USK 13/24. -/
def uskKolektivni : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article := "čl. 27 st. 4" }

/-- Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine. -/
def fbih : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10", article := "čl. 33 st. 1" }

/-- The ten ranks of USK decision 13/24 čl. II; the federal čl. 9 has them too, and one above them. -/
inductive Cin where
  | generalniInspektor | glavniInspektor | samostalniInspektor | visiInspektor | inspektor
  | mladjiInspektor | starijiNarednik | narednik | starijiPolicajac | policajac
  deriving Repr, DecidableEq

/-- USK decision 13/24 čl. II, in hundredths. -/
def koefUsk : Cin → Nat
  | .generalniInspektor => 695 | .glavniInspektor => 590 | .samostalniInspektor => 490 | .visiInspektor => 430
  | .inspektor => 400 | .mladjiInspektor => 360 | .starijiNarednik => 330 | .narednik => 310
  | .starijiPolicajac => 290 | .policajac => 270

/-- FBiH law čl. 9, in hundredths. -/
def koefFbih : Cin → Nat
  | .generalniInspektor => 695 | .glavniInspektor => 590 | .samostalniInspektor => 490 | .visiInspektor => 430
  | .inspektor => 400 | .mladjiInspektor => 360 | .starijiNarednik => 330 | .narednik => 310
  | .starijiPolicajac => 290 | .policajac => 270

/-- One month's salary of a post that exists with the same rank in the USK police administration and at the federal level. -/
structure Situation where
  /-- police officer of the Uprava policije of the USK ministry -/
  policijskiSluzbenikUsk : Bool
  punoRadnoVrijeme : Bool
  /-- the month the salary is for, `YYYYMM` -/
  mjesec : Nat
  cin : Cin
  /-- full years of service, the same for the two salaries compared -/
  godineStaza : Nat
  /-- special supplement set for the federal post, in percent (FBiH čl. 10) -/
  federalniDodatak : Nat
  /-- average net salary in the Federation, last published figure, in fening -/
  prosjecnaNetoPlaca : Nat
  deriving Repr, DecidableEq

/-! Salaries (the conduct) are counted in 1/20.000 fening, so that every product below is exact: base in fening × coefficient in
hundredths × 200. -/

/-- 70 % of the average net salary. -/
def pod70 (s : Situation) : Nat := 14000 * s.prosjecnaNetoPlaca

/-- The canton's product: 385,00 KM times the coefficient. -/
def umnozakUsk (s : Situation) : Nat := 38500 * koefUsk s.cin * 200

/-- The federal product: 425,00 KM times the coefficient. -/
def umnozakFbih (s : Situation) : Nat := 42500 * koefFbih s.cin * 200

/-- The federal basic salary without years of service, with the floor of čl. 6 st. 3 and 4. -/
def osnovnaFbih (s : Situation) : Nat := max (umnozakFbih s) (pod70 s)

/-- The federal salary of the post, wide reading: with 0,5 % for each full year up to 20 %, and the supplement. -/
def placaFbih (s : Situation) : Nat :=
  osnovnaFbih s + osnovnaFbih s * min s.godineStaza 40 / 200 + osnovnaFbih s * s.federalniDodatak / 100

/-- USK collective agreement 13/24 čl. 27 st. 4: where the product is below 70 % of the average, 70 % is paid instead. -/
def isplataPoda : Exception Situation where
  source := uskKolektivni
  holds s := umnozakUsk s < pod70 s

/-- USK agreement 15/24 čl. 1 and 2 with decision 13/24 čl. II: an officer of the USK police administration, full working time, a month from
April to December 2024; the basic salary is 385,00 KM times the coefficient of the rank. In force since 2. 4. 2024. -/
def osnovica385 : Norm Situation Nat where
  source := usk
  enacted := 20240402
  scope s := s.policijskiSluzbenikUsk = true ∧ s.punoRadnoVrijeme = true ∧ 202404 ≤ s.mjesec ∧ s.mjesec ≤ 202412
  exceptions := [isplataPoda]
  deontic := .duty fun s placa => placa = umnozakUsk s

/-- FBiH čl. 33 st. 1 for the months of 2024, when the federal base was 425,00 KM (federal agreement 8/24 čl. 1, 2): the basic salary of the
post in the canton is at most 90 % of the salary of that post at the federal level, here on the wide reading. -/
def plafon : Norm Situation Nat where
  source := fbih
  enacted := 20100730
  scope s := s.policijskiSluzbenikUsk = true ∧ s.punoRadnoVrijeme = true ∧ 202401 ≤ s.mjesec ∧ s.mjesec ≤ 202412
  deontic := .duty fun s placa => 100 * placa ≤ 90 * placaFbih s

/-- The same cap on the narrow reading: basic salary against basic salary, years of service on neither side. -/
def plafonUzi : Norm Situation Nat :=
  { plafon with deontic := .duty fun s placa => 100 * placa ≤ 90 * osnovnaFbih s }

/-- June 2024, a glavni inspektor (5,90) without a full year of service to count, a federal post without a supplement, average net salary
1.500 KM (a figure chosen for the example). -/
def svjedok : Situation := ⟨true, true, 202406, .glavniInspektor, 0, 0, 150000⟩

theorem osnovica_applies {s : Situation} (h : osnovica385.scope s) (hp : ¬ umnozakUsk s < pod70 s) : osnovica385.applies s := by
  refine ⟨h, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  exact hp

/-- The USK agreement has the officer paid 385 × 5,90 = 2.271,50 KM; the federal law allows at most 90 % of 425 × 5,90 = 2.507,50 KM, that is
2.256,75 KM. The post is in the USK police administration, full time, in a month both rules cover, and the product is far above 70 % of the
average. The norms are of two legal orders, and neither text gives way to the other. -/
theorem conflict : GenuineConflict osnovica385 plafon := by
  refine ⟨svjedok, ⟨osnovica_applies ⟨rfl, rfl, by decide, by decide⟩ (by decide),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c hc
  have h1 : c = umnozakUsk svjedok := hc.1
  have h2 : 100 * c ≤ 90 * placaFbih svjedok := hc.2
  rw [h1] at h2
  exact absurd h2 (by decide)

/-- On the narrow reading the two collide for every rank, every length of service and every supplement, in each month from April to December
2024, while 70 % of the average stays at or below the canton's product. -/
theorem collide_narrow {s : Situation} (h : osnovica385.scope s) (hp : ¬ umnozakUsk s < pod70 s) :
    Collide osnovica385 plafonUzi s := by
  refine ⟨osnovica_applies h hp, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, Nat.le_trans (by decide) h.2.2.1, h.2.2.2⟩, ?_⟩
  intro c hc
  have h1 : c = umnozakUsk s := hc.1
  have h2 : 100 * c ≤ 90 * osnovnaFbih s := hc.2
  have hk : koefUsk s.cin = koefFbih s.cin := by cases s.cin <;> rfl
  have hpos : 270 ≤ koefFbih s.cin := by cases s.cin <;> decide
  simp only [osnovnaFbih, umnozakUsk, umnozakFbih, hk] at h1 h2 hp
  omega

theorem conflict_narrow : GenuineConflict osnovica385 plafonUzi :=
  ⟨svjedok, collide_narrow ⟨rfl, rfl, by decide, by decide⟩ (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Rounding does not matter: any amount within 14 KM of the witness's product is still above the cap. -/
theorem margin (c : Nat) (h : umnozakUsk svjedok ≤ c + 1400 * 20000) : ¬ 100 * c ≤ 90 * placaFbih svjedok := by
  have h1 : umnozakUsk svjedok = 4543000000 := by decide
  have h2 : placaFbih svjedok = 5015000000 := by decide
  rw [h1] at h
  rw [h2]
  omega

/-- Control: with a base of 382,50 KM the federal coefficients keep the cap exactly, so the excess comes from the base. -/
theorem base_382_50_keeps_both (k : Cin) : 100 * (38250 * koefUsk k * 200) = 90 * (42500 * koefFbih k * 200) := by
  cases k <;> rfl

/-- Control: on the wide reading a supplement of 1 % for the federal post, or two counted years of service, is enough for the cap to hold.
So on that reading the conflict is there only for posts without a supplement and officers with at most one full year. -/
theorem wide_reading_limits :
    ¬ Collide osnovica385 plafon { svjedok with federalniDodatak := 1 } ∧
    ¬ Collide osnovica385 plafon { svjedok with godineStaza := 2 } ∧
    Collide osnovica385 plafon { svjedok with godineStaza := 1 } := by
  refine ⟨fun h => h.2.2 _ ⟨rfl, ?_⟩, fun h => h.2.2 _ ⟨rfl, ?_⟩, osnovica_applies ⟨rfl, rfl, by decide, by decide⟩ (by decide),
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, ?_⟩
  · show 100 * umnozakUsk _ ≤ 90 * placaFbih _
    decide
  · show 100 * umnozakUsk _ ≤ 90 * placaFbih _
    decide
  · intro c hc
    have h1 : c = umnozakUsk { svjedok with godineStaza := 1 } := hc.1
    have h2 : 100 * c ≤ 90 * placaFbih { svjedok with godineStaza := 1 } := hc.2
    rw [h1] at h2
    exact absurd h2 (by decide)

end BihLaw.Findings.Bih2454CrossCheck
