import BihLaw.Patterns.Numeric
import BihLaw.Temporal

/-!
# BIH-1633 (rejected): barriers in existing buildings in Zapadnohercegovački kanton: removed within five years of the law of 2024 (ŽZH Zakon o građenju čl. 9 st. 2) vs the federal decree's two years, to 4. 8. 2011 (FBiH Uredba 48/09 čl. 65 st. 1, čl. 60 st. 1)

Examined in MH-1209. This module also holds the federal norms and the general theorems for the twins BIH-1634 to BIH-1637.

**The decree.** Uredba o prostornim standardima … (Službene novine Federacije BiH 48/09, 99/14), in force 4. 8. 2009 (published
27. 7. 2009; čl. 68, the eighth day).
* čl. 65 st. 1: 'Građevine javne i poslovne namjene moraju ispuniti uvjete pristupačnosti propisane ovom Uredbom u roku od dvije godine
  od dana njenog stupanja na snagu.'
* čl. 60 st. 1: 'Novčanom kaznom … kaznit će se pravna osoba koja u roku iz članom 65. st. 1. i 2. ne izvrši prilagođavanje svih javnih i
  drugih izgrađenih površina za potrebe osoba sa umanjenim tjelesnim mogućnostima.'

**The cantonal law.** Zakon o građenju (Narodne novine Županije Zapadnohercegovačke 7/24, 23/25), in force 30. 3. 2024.
* čl. 9 st. 1: 'Građevine javne i poslovne namjene, stambene i stambeno-poslovne namjene s deset i više stanova, moraju se projektirati i
  graditi tako da se osobama sa smanjenim tjelesnim mogućnostima osigurava nesmetan pristup, kretanje, boravak i rad.'
* st. 2: 'U građevinama iz stavka (1) ovog članka za koje je izdana građevna dozvola, odnosno koje su izgrađene prije donošenja ovog
  Zakona, arhitektonske barijere koje onemogućavaju pristup i kretanje … uklonit će se u roku od pet godina od stupanja na snagu ovog
  Zakona.' St. 3: the owner or the investor answers for the removal.
* čl. 96 st. 6: until the canton has its own decree on accessibility (st. 2), the federal by-laws apply 'ukoliko nisu u suprotnosti sa
  ovim Zakonom'.

**Why rejected: a period for performing a duty is an outer limit, not leave to wait.**
* The cantonal clause commands ('uklonit će se'); it says nowhere that the owner may keep the barrier until the last day, or that another
  act's earlier date is put off. Čl. 65 commands too. Two duties to act by a day are honoured by acting by the earlier day
  (`compatible`), as BIH-0133, BIH-0179 and BIH-0845 were decided.
* BIH-0632 read a time limit as a permission because as an outer limit it would have added nothing for anyone who builds. Here the
  outer limit has work of its own: the clause also covers blocks of flats, which čl. 65 st. 1 leaves out (`flats_only_cantonal`), and it
  makes the removal a duty under the canton's law, for its own authorities.
* An owner who kept a barrier past 4. 8. 2011 has broken the decree. The later cantonal period neither cures that nor asks for it.
* Čl. 96 st. 6 points the same way: the canton keeps the federal rules beside its law.

`conflict_if_leave` records the reading not taken: were the five years leave to keep the barrier, the pair would be a genuine conflict and
the finding should be reopened.

Modelling choices. Situation: a building standing on 4. 8. 2009. Conduct: the day on which the building comes to meet the decree's conditions,
its barriers removed with that (the decree asks more than the canton, so a day that serves for the decree serves for both). The exceptions
for heritage and protected nature (čl. 52, 53) only take buildings out of the decree and are left out: no collision without them, none
with them.
-/

namespace BihLaw.Findings.Bih1633

open BihLaw

/-- A building standing on 4. 8. 2009. -/
structure Building where
  /-- 'javne i poslovne namjene' (decree čl. 5 st. 2; the cantonal laws: public, service and business buildings). -/
  publicOrBusiness : Bool
  /-- Number of flats. -/
  flats : Nat
  /-- Permit issued, or built, before the cantonal law was adopted. -/
  beforeCantonalLaw : Bool
  /-- It has a barrier that prevents access and movement. -/
  barrier : Bool
  /-- Its owner is a legal person. -/
  legalPerson : Bool
  deriving DecidableEq, Repr

def decreeSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima",
    gazette := "Službene novine Federacije BiH 48/09, 99/14", article }

/-- Two years from 4. 8. 2009. -/
def decreeEnd : Date := ⟨2011, 8, 4⟩

/-- Čl. 65 st. 1 (quoted above). Conditions encoded: a public or business building (čl. 5 st. 2). Compliant: the conditions met by
4. 8. 2011. -/
def decree : Norm Building Date :=
  { source := decreeSource "čl. 65 st. 1"
    enacted := 20090804
    scope := fun b => b.publicOrBusiness = true
    deontic := .duty fun _ d => d ≤ decreeEnd }

/-- Čl. 60 st. 1 (quoted above), as the conduct it requires on pain of a fine. Conditions encoded: the owner is a legal person, the
building one of čl. 65 st. 1. -/
def penal : Norm Building Date :=
  { source := decreeSource "čl. 60 st. 1"
    enacted := 20090804
    scope := fun b => b.publicOrBusiness = true ∧ b.legalPerson = true
    deontic := .duty fun _ d => d ≤ decreeEnd }

/-! ## Two duties to act by a day -/

/-- Two duties to act by a day are honoured by acting by the earlier one, whatever the two days are. -/
theorem no_clash {S : Type} (e f : Date) (s : S) :
    ¬ Deontic.Clash (.duty fun (_ : S) (d : Date) => d ≤ e) (.duty fun _ d => d ≤ f) s := by
  intro h
  by_cases hef : e ≤ f
  · exact h e ⟨Nat.le_refl e.key, hef⟩
  · exact h f ⟨Nat.le_of_lt (Nat.lt_of_not_le hef), Nat.le_refl f.key⟩

/-- So a cantonal duty to remove the barriers by some day is in no genuine conflict with čl. 65 st. 1, whatever its conditions and
its day. -/
theorem not_genuine_of_period (n : Norm Building Date) (e : Date) (h : n.deontic = .duty fun _ d => d ≤ e) :
    ¬ GenuineConflict n decree :=
  Patterns.not_genuine_of_no_clash fun s => by rw [h]; exact no_clash e decreeEnd s

/-- Nor with the fine of čl. 60 st. 1. -/
theorem not_genuine_penal_of_period (n : Norm Building Date) (e : Date) (h : n.deontic = .duty fun _ d => d ≤ e) :
    ¬ GenuineConflict n penal :=
  Patterns.not_genuine_of_no_clash fun s => by rw [h]; exact no_clash e decreeEnd s

/-! ## The canton -/

def zzhSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article := "čl. 9 st. 2" }

/-- Five years from 30. 3. 2024. -/
def cantonalEnd : Date := ⟨2029, 3, 30⟩

/-- Čl. 9 st. 2 with st. 1 (quoted above). Conditions encoded: a public or business building or one with ten or more flats; the permit
issued or the building built before the law; a barrier. Compliant: removed by 30. 3. 2029. -/
def cantonal : Norm Building Date :=
  { source := zzhSource
    enacted := 20240330
    scope := fun b => (b.publicOrBusiness = true ∨ 10 ≤ b.flats) ∧ b.beforeCantonalLaw = true ∧ b.barrier = true
    deontic := .duty fun _ d => d ≤ cantonalEnd }

/-- Every day that is in time under the decree is in time under the cantonal law. -/
theorem compatible (d : Date) (h : d ≤ decreeEnd) : d ≤ cantonalEnd :=
  Nat.le_trans h (by decide)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict cantonal decree :=
  not_genuine_of_period cantonal cantonalEnd rfl

theorem not_genuine_penal : ¬ GenuineConflict cantonal penal :=
  not_genuine_penal_of_period cantonal cantonalEnd rfl

/-- A company's shop with steps at its only entrance. -/
def shop : Building :=
  { publicOrBusiness := true, flats := 0, beforeCantonalLaw := true, barrier := true, legalPerson := true }

/-- All three norms govern it: the theorems above are not vacuous. -/
theorem all_govern : cantonal.applies shop ∧ decree.applies shop ∧ penal.applies shop :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩⟩

/-- A block of twelve flats with a barrier. -/
def block : Building :=
  { publicOrBusiness := false, flats := 12, beforeCantonalLaw := true, barrier := true, legalPerson := false }

/-- The cantonal period governs the block and čl. 65 st. 1 does not: read as an outer limit, the clause still has work of its own. -/
theorem flats_only_cantonal : cantonal.applies block ∧ ¬ decree.applies block :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (by decide), rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

/-! ## The reading not taken -/

/-- The five years as leave to keep the barrier up to their last day. -/
def asLeave : Norm Building Date :=
  { cantonal with deontic := .permission fun _ d => d ≤ cantonalEnd }

/-- On that reading a barrier removed on 1. 6. 2027 is in time under the one act and late under the other, and no rule settles it. -/
theorem conflict_if_leave : GenuineConflict asLeave decree :=
  ⟨shop, ⟨Norm.applies_of_no_exceptions rfl all_govern.1.1, all_govern.2.1, ⟨2027, 6, 1⟩, by decide, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1633
