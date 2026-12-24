import BihLaw.Findings.Bih1633

/-!
# BIH-1639 (rejected): barriers in existing buildings in Kanton Sarajevo: removed within three years of the law of 2017 (KS Zakon o prostornom uređenju čl. 90 st. 2) vs the federal decree's two years, to 4. 8. 2011 (FBiH Uredba 48/09 čl. 65 st. 1, čl. 60 st. 1)

Examined in MH-1210, with its twin BIH-1633 (MH-1209), whose module holds the federal norms (čl. 65 st. 1 and čl. 60 st. 1, quoted there), the
situation type and the general theorems.

**The cantonal law.** Zakon o prostornom uređenju Kantona Sarajevo (Službene novine Kantona Sarajevo 24/17, 1/18), in force 30. 6. 2017
(published 22. 6. 2017; čl. 183, the eighth day).
* čl. 90 st. 1: 'Građevine sa više stambenih jedinica, javni objekti, te uslužni i privredni objekti moraju biti projektovani i izgrađeni tako da
  je licima sa umanjenim tjelesnim sposobnostima trajno osiguran nesmetan pristup, kretanje, boravak i rad.'
* st. 2: 'U građevinama iz stava (1) ovog člana za koje je doneseno odobrenje za građenje ili koje su izgrađene prije donošenja ovog zakona,
  barijere koje onemogućavaju pristup i kretanje … ukloniti će se u roku od tri godine od dana stupanja na snagu ovog zakona.'
* st. 3: the owner or the investor answers for the removal, at the owner's cost.
* čl. 180 keeps the cantonal decree 5/00 on barriers in application 'u smislu odredbi člana 67. stav (2)', which speaks of the conditions; that
  decree sets no period for existing buildings (`documentation/leads/mh-1211-accessibility-cantons.md`).

**Why rejected: a period for performing a duty is an outer limit, not leave to wait.** St. 2 commands ('ukloniti će se') and says nowhere that the
owner may keep the barrier until the last day, or that another act's earlier date is put off. Whoever meets čl. 65 st. 1 in time has met it
too (`compatible`). Read so, the clause still has work of its own: it covers blocks of flats, which čl. 65 st. 1 leaves out
(`flats_only_cantonal`), unlike the time limit of BIH-0632.
An owner who kept a barrier past 4. 8. 2011 has broken the decree, and the later period does not cure that.

`conflict_if_leave` records the reading not taken; on it the finding should be reopened.

Modelling choices: those of BIH-1633. 'više stambenih jedinica' is read as two or more flats; 'javni objekti, te uslužni i privredni objekti' as the public and business buildings of
the decree, the widest reading.
-/

namespace BihLaw.Findings.Bih1639

open BihLaw Bih1633

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18",
    article := "čl. 90 st. 2" }

/-- Three years from 30. 6. 2017. -/
def cantonalEnd : Date := ⟨2020, 6, 30⟩

/-- Čl. 90 st. 2 with st. 1 (quoted above). Conditions encoded: a public, service or business building or one with several flats; the
permit issued or the building built before the law; a barrier. Compliant: removed by `cantonalEnd`. -/
def cantonal : Norm Building Date :=
  { source := cantonalSource
    enacted := 20170630
    scope := fun b => (b.publicOrBusiness = true ∨ 2 ≤ b.flats) ∧ b.beforeCantonalLaw = true ∧ b.barrier = true
    deontic := .duty fun _ d => d ≤ cantonalEnd }

/-- Every day that is in time under the decree is in time under the cantonal law. -/
theorem compatible (d : Date) (h : d ≤ decreeEnd) : d ≤ cantonalEnd :=
  Nat.le_trans h (by decide)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict cantonal decree :=
  not_genuine_of_period cantonal cantonalEnd rfl

theorem not_genuine_penal : ¬ GenuineConflict cantonal penal :=
  not_genuine_penal_of_period cantonal cantonalEnd rfl

/-- All three norms govern the shop of BIH-1633: the theorems above are not vacuous. -/
theorem all_govern : cantonal.applies shop ∧ decree.applies shop ∧ penal.applies shop :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩, Bih1633.all_govern.2⟩

/-- The cantonal period governs a block of flats and čl. 65 st. 1 does not. -/
theorem flats_only_cantonal : cantonal.applies block ∧ ¬ decree.applies block :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (by decide), rfl, rfl⟩, Bih1633.flats_only_cantonal.2⟩

/-- The reading not taken: the period as leave to keep the barrier up to its last day. -/
def asLeave : Norm Building Date :=
  { cantonal with deontic := .permission fun _ d => d ≤ cantonalEnd }

/-- On that reading a barrier removed on 1. 6. 2019 is in time under the one act and late under the other. -/
theorem conflict_if_leave : GenuineConflict asLeave decree :=
  ⟨shop, ⟨Norm.applies_of_no_exceptions rfl all_govern.1.1, all_govern.2.1, ⟨2019, 6, 1⟩, by decide, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1639
