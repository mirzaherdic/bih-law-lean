import BihLaw.Findings.Bih3425CrossCheck

/-!
# BIH-3453, cross-check (MH-2513)

Second formalization, made from the claim and the articles alone.

Tuzlanski kanton: a person against whom criminal proceedings are conducted for an offence of a list cannot be employed in a
primary school (čl. 75a st. 1 tač. e) or a secondary school (čl. 94a st. 1 tač. e). Part of the list applies whatever the
penalty. FBiH Zakon o krivičnom postupku čl. 19: for offences of up to five years the consequences of proceedings begin with
the convicting judgment.

The situations and the norm of čl. 19 are those of the cross-check of BIH-3425.
-/

namespace BihLaw.Findings.Bih3453CrossCheck

open BihLaw.Findings.Bih3425CrossCheck

/-- The offences of čl. 88 st. 1 of the law on primary schools; čl. 106 st. 1 of the law on secondary schools has the same list:
"krivična djela podmićivanja i protiv službene i druge odgovorne dužnosti, krivična djela protiv spolne slobode i morala ili za
druga krivična djela za koja se može izreći kazna zatvora veća od pet godina …, kao i za krivična djela Izazivanje nacionalne,
rasne i vjerske mržnje, … Teška tjelesna povreda, … Nasilje u porodici, … Krivotvorenje isprave i Posebni slučajevi krivotvorenja
isprave, … bez obzira na visinu zaprijećene kazne". -/
def Listed (s : Case) : Prop := s.offence ≠ .other ∨ 60 < s.maxPrisonMonths

/-- Закон о основном одгоју и образовању čl. 75a st. 1: "Da bi zasnovala radni odnos u školi, osoba mora ispunjavati sljedeće opće
uvjete: … e) da se protiv nje ne vodi kazneni postupak za neko od kaznenih djela iz članka 88. stavak (1)." Conditions: a post
in a primary school of the canton, proceedings that run, and an offence of that list. The reference takes over the offences
('za neko od kaznenih djela iz'), not the confirmed indictment čl. 88 st. 1 asks for a suspension, so no stage is named. -/
def primary : Norm Case Decision :=
  bar { jurisdiction := .canton "Tuzlanski"
        rank := .law
        act := "Закон о основном одгоју и образовању"
        gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25"
        article := "čl. 75a st. 1 tač. e" }
    fun s => s.canton = "Tuzlanski" ∧ s.aim = .primarySchoolPost ∧ s.proceedingsRun = true ∧ Listed s

/-- Закон о средњем образовању и одгоју čl. 94a st. 1: "… e) da se protiv nje ne vodi kazneni postupak za neko od kaznenih djela
iz članka 106. stavak (1) ovog zakona." -/
def secondary : Norm Case Decision :=
  bar { jurisdiction := .canton "Tuzlanski"
        rank := .law
        act := "Закон о средњем образовању и одгоју"
        gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25"
        article := "čl. 94a st. 1 tač. e" }
    fun s => s.canton = "Tuzlanski" ∧ s.aim = .secondarySchoolPost ∧ s.proceedingsRun = true ∧ Listed s

/-- The charged person, but for forging a document (Krivični zakon FBiH čl. 373 st. 1: a fine or prison of up to three years),
which the list names. -/
def forger (aim : Aim) : Case := { chargedPerson "Tuzlanski" aim with offence := .listedByName }

theorem procedural_applies_forger (aim : Aim) : procedural.applies (forger aim) := by
  obtain ⟨⟨h1, h2, h3, h4⟩, _⟩ := procedural_applies "Tuzlanski" aim
  refine ⟨⟨h1, h2, h3, h4⟩, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  cases h

/-- Witness: an applicant for a post in a primary school with a confirmed indictment for forging a document, no judgment, and nothing
else against them. The offence is on the list, so čl. 75a keeps them out; it is punishable by at most three years, so under
čl. 19 the proceedings do not have that consequence before a convicting judgment. Two legal orders, no clause of priority. -/
theorem conflict : GenuineConflict primary procedural :=
  genuine_of _ _ _ (forger .primarySchoolPost) rfl ⟨rfl, rfl, rfl, Or.inl (by decide)⟩
    (procedural_applies_forger _) rfl

/-- The same for a post in a secondary school. -/
theorem conflict_secondary : GenuineConflict secondary procedural :=
  genuine_of _ _ _ (forger .secondarySchoolPost) rfl ⟨rfl, rfl, rfl, Or.inl (by decide)⟩
    (procedural_applies_forger _) rfl

/-- Control: for an offence outside the list (at most five years, not named) the cantonal laws do not apply. -/
theorem no_collision_unlisted {s : Case} (ho : s.offence = .other) (hl : s.Lighter) :
    ¬ Collide primary procedural s ∧ ¬ Collide secondary procedural s := by
  have h : ¬ Listed s := by
    intro h
    rcases h with h | h
    · exact h ho
    · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hl)
  exact ⟨fun hc => h hc.1.1.2.2.2, fun hc => h hc.1.1.2.2.2⟩

/-- The open reading: both points name no stage, only that proceedings run. If čl. 19 supplies the first day, nothing collides. -/
theorem no_conflict_if_timing_rule :
    ¬ GenuineConflict (timed primary) procedural ∧ ¬ GenuineConflict (timed secondary) procedural :=
  ⟨not_genuine_if_timing_rule _, not_genuine_if_timing_rule _⟩


end BihLaw.Findings.Bih3453CrossCheck
