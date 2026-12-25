import BihLaw.Defeasible

/-!
# BIH-1490, cross-check (MH-1359)

Written from the claim and the two acts in `corpus/`, without the first formalization.

The law of the Srednjobosanski kanton guarantees each of its police officers a basic salary of at least 70 % of
the average net salary in the Federation. The federal law caps the basic salary in a canton at 90 % of the salary
for the same or a similar post at the federal level. The federal salary is itself guaranteed only at 70 % of the
same average, so where it lies below 7/9 (77,8 %) of the average, 90 % of it is below the cantonal minimum.

Amounts are whole fening a month. Products with percentages are compared without division.
-/

namespace BihLaw.Findings.Bih1490CrossCheck

/-- A month's basic salary to be fixed for one police post. Amounts are in fening, all for the same rank and the
same years of service. -/
structure Slucaj where
  /-- The officer is a 'policijski službenik Ministarstva zaposlen u Upravi policije' of the SBK Ministry of the
  Interior (SBK čl. 1, čl. 2 a); so also a police officer 'u kantonalnim ministarstvima unutrašnjih poslova'
  (FBiH čl. 31 st. 1). -/
  sluzbenikMupSbk : Bool
  /-- 'puno radno vrijeme': 40 hours a week (SBK čl. 6 st. 2, 6; FBiH čl. 6 st. 2, 6). Part-time pay is
  proportional (st. 5 of both articles). -/
  punoRadnoVrijeme : Bool
  /-- The federal level has the same post ('ista … radna mjesta', FBiH čl. 33 st. 1). -/
  istoFederalnoMjesto : Bool
  /-- The federal level has a similar post ('ili slična radna mjesta', FBiH čl. 33 st. 1). -/
  slicnoFederalnoMjesto : Bool
  /-- 'prosječna netoplaća isplaćena u Federaciji Bosne i Hercegovine, prema posljednjem objavljenom statističkom
  podatku': the same figure in both acts. -/
  prosjecnaNetoplaca : Nat
  /-- SBK čl. 6 st. 1 and 4: base × point × coefficient, before the minimum. -/
  umnozakSbk : Nat
  /-- FBiH čl. 6 st. 1 and 4: base × coefficient for the federal post, before the federal minimum. -/
  umnozakFbih : Nat
  /-- Supplements that are part of the federal 'plaća' but not of the 'osnovna plaća' (FBiH čl. 7 st. 2, čl. 10). -/
  dodaciFbih : Nat

/-- The basic salary for the federal post, in hundredths of a fening: the product, or 70 % of the average where the
product is less (FBiH čl. 6 st. 3 and 4). -/
def osnovnaFbih100 (s : Slucaj) : Nat :=
  if 100 * s.umnozakFbih < 70 * s.prosjecnaNetoplaca then 70 * s.prosjecnaNetoplaca else 100 * s.umnozakFbih

/-- 'plaća za takva radna mjesta na federalnom nivou' in the reading that leaves the cantons most room: the whole
federal 'plaća' (čl. 7 st. 2), the basic salary with its supplements, in hundredths of a fening. -/
def placaFbih100 (s : Slucaj) : Nat := osnovnaFbih100 s + 100 * s.dodaciFbih

/-- The canton's law. In force on the day after its publication on 24 October 2011 (čl. 36); čl. 6 in the text of
6/19. -/
def izvorSbk (clan : String) : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .law
  act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona"
  gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26"
  article := clan

/-- The federal law. In force on the day after its publication on 29 July 2010 (čl. 41). -/
def izvorFbih (clan : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 45/10"
  article := clan

/-- SBK čl. 6 st. 3: 'Osnovna plaća policijskoga službenika ne može biti manja od 70% prosječne netoplaće isplaćene u
Federaciji Bosne i Hercegovine …, prema posljednjem objavljenom statističkom podatku.' Conditions: a police officer
of the SBK Ministry (čl. 1, čl. 2 a), full time (st. 2, 5). -/
def najmanje : Norm Slucaj Nat where
  source := izvorSbk "čl. 6 st. 3"
  enacted := 20111025
  scope s := s.sluzbenikMupSbk = true ∧ s.punoRadnoVrijeme = true
  deontic := .duty fun s c => 70 * s.prosjecnaNetoplaca ≤ 100 * c

/-- SBK čl. 6 st. 4: 'Ako množenjem utvrđene osnovice i boda za obračun plaće s pripadajućim koeficijentom platnog
razreda osnovna plaća iznosi manje od 70% prosječne plaće iz stava (3) ovoga člana, policijskom službeniku isplatit
će se plaća u iznosu iz stava (3) ovoga člana.' The conditions of st. 3 and a product below the minimum; the salary
is that 70 %, rounded up to a whole fening. -/
def isplata : Norm Slucaj Nat where
  source := izvorSbk "čl. 6 st. 4"
  enacted := 20111025
  scope s := s.sluzbenikMupSbk = true ∧ s.punoRadnoVrijeme = true ∧
    100 * s.umnozakSbk < 70 * s.prosjecnaNetoplaca
  deontic := .duty fun s c => 70 * s.prosjecnaNetoplaca ≤ 100 * c ∧ 100 * c < 70 * s.prosjecnaNetoplaca + 100

/-- FBiH čl. 33 st. 1: 'Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s
tim da osnovna plaća za ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na
federalnom nivou.' Conditions: a cantonal police officer (čl. 31 st. 1), a same or similar federal post, and full
time, for which both levels state the basic salary (čl. 6 st. 2). The union's consent concerns how the coefficients
are adopted; the limit does not depend on it. The act names no exception for the 70 % minimum. -/
def najvise : Norm Slucaj Nat where
  source := izvorFbih "čl. 33 st. 1"
  enacted := 20100730
  scope s := s.sluzbenikMupSbk = true ∧ s.punoRadnoVrijeme = true ∧
    (s.istoFederalnoMjesto = true ∨ s.slicnoFederalnoMjesto = true)
  deontic := .duty fun s c => 100 * (100 * c) ≤ 90 * placaFbih100 s

/-- The federal law's own minimum (čl. 6 st. 3) holds in every case, so no case below rests on an unlawfully low
federal salary. -/
theorem federalni_minimum (s : Slucaj) : 70 * s.prosjecnaNetoplaca ≤ osnovnaFbih100 s := by
  unfold osnovnaFbih100
  split <;> omega

/-- Whenever both norms apply and the federal salary is below 7/9 of the average, no basic salary meets both. -/
theorem collide_below (s : Slucaj) (ha : najmanje.applies s) (hb : najvise.applies s)
    (h : 9 * placaFbih100 s < 7 * (100 * s.prosjecnaNetoplaca)) : Collide najmanje najvise s := by
  refine ⟨ha, hb, ?_⟩
  intro c hc
  have h₁ : 70 * s.prosjecnaNetoplaca ≤ 100 * c := hc.1
  have h₂ : 100 * (100 * c) ≤ 90 * placaFbih100 s := hc.2
  omega

/-- Control: from 7/9 of the average on (with one fening's room for rounding) the two norms do not collide. -/
theorem no_collision_above (s : Slucaj)
    (h : 7 * (100 * s.prosjecnaNetoplaca) + 1000 ≤ 9 * placaFbih100 s) : ¬ Collide najmanje najvise s := by
  intro hc
  apply hc.2.2 ((70 * s.prosjecnaNetoplaca + 99) / 100)
  constructor
  · show 70 * s.prosjecnaNetoplaca ≤ 100 * ((70 * s.prosjecnaNetoplaca + 99) / 100)
    omega
  · show 100 * (100 * ((70 * s.prosjecnaNetoplaca + 99) / 100)) ≤ 90 * placaFbih100 s
    omega

/-- A 'policajac' of the SBK police, full time, first year of service. The average net salary is 1.700,00 KM. The
same federal post pays 1.250,00 KM without supplements, above the federal minimum of 1.190,00 KM. The cantonal
product is 1.100,00 KM. -/
def svjedok : Slucaj where
  sluzbenikMupSbk := true
  punoRadnoVrijeme := true
  istoFederalnoMjesto := true
  slicnoFederalnoMjesto := false
  prosjecnaNetoplaca := 170000
  umnozakSbk := 110000
  umnozakFbih := 125000
  dodaciFbih := 0

theorem svjedok_najmanje : najmanje.applies svjedok :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem svjedok_isplata : isplata.applies svjedok :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩

theorem svjedok_najvise : najvise.applies svjedok :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩

/-- **The conflict.** In the witness case the canton's law requires at least 1.190,00 KM (70 % of 1.700,00) and the
federal law allows at most 1.125,00 KM (90 % of 1.250,00). Both govern the case: the officer is a full-time police
officer of the SBK Ministry, and the federal level has the same post. The norms belong to different legal orders and
neither act has a clause that gives way to the other, so no reconciling rule decides it. -/
theorem conflict : GenuineConflict najmanje najvise :=
  ⟨svjedok, collide_below svjedok svjedok_najmanje svjedok_najvise (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for čl. 6 st. 4, which orders the payment of the 70 % where the cantonal product is lower. -/
theorem conflict_isplata : GenuineConflict isplata najvise := by
  refine ⟨svjedok, ⟨svjedok_isplata, svjedok_najvise, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c hc
  have h₁ : 70 * 170000 ≤ 100 * c := hc.1.1
  have h₂ : 100 * (100 * c) ≤ 90 * placaFbih100 svjedok := hc.2
  have h₃ : placaFbih100 svjedok = 12500000 := by decide
  omega

end BihLaw.Findings.Bih1490CrossCheck
