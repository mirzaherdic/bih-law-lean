import BihLaw.Defeasible

/-!
# BIH-3931: association that brings the court claim of a person whose data were misused, in their name: allowed (state Zakon o zaštiti ličnih podataka čl. 111 with 110) vs not on the list of representatives (FBiH Zakon o parničnom postupku čl. 301 st. 1): settled for the state law

Formalized in MH-109; rejected.

**The procedure law.**
* Čl. 1: 'Ovim zakonom se određuju pravila postupka na osnovu kojih općinski sudovi, kantonalni sudovi i Vrhovni sud Federacije Bosne i Hercegovine … raspravljaju i odlučuju u građanskopravnim sporovima ako posebnim zakonom nije drugačije određeno.'
* Čl. 301 st. 1: 'Punomoćnik može biti advokat, advokatsko društvo ili uposlenik službe za besplatnu pravnu pomoć, kao i za pravna lica uposlenik tog pravnog lica, a za fizička lica bračni, odnosno vanbračni drug stranke ili srodnik stranke po krvi …' St. 3 adds, in
  labour disputes, a person employed for legal aid at a trade union.
* Čl. 309 st. 4: the court watches throughout whether the representative is authorised, and annuls the acts of one who is not.

**The state law** (12/25).
* Čl. 111, 'Zastupanje nosilaca podataka': 'Nosilac podataka ima pravo dati ovlaštenje neprofitnom organu, organizaciji ili udruženju osnovanom u skladu sa zakonom, čija je svrha osnivanja ostvarivanje ciljeva od javnog interesa i koje je aktivno u oblasti zaštite prava i
  sloboda nosioca podataka …, da u njegovo ime ostvaruju prava iz čl. 108, 109. i 110. ovog zakona, kao i da u njegovo ime i za njegov račun ostvaruju pravo na naknadu štete.'
* Čl. 110 st. 1: the right to judicial protection against a controller or processor. St. 2: 'Postupak sudske zaštite iz stava (1) ovog člana vodi se u skladu sa zakonima kojima se uređuje parnični postupak.'

**Why it is settled.** The procedure law applies 'ako posebnim zakonom nije' provided otherwise. Čl. 111 of the state law provides otherwise, for one kind of claim: who may act for the person. Where this law means only the Federation's laws it says so ('ovim ili drugim zakonom Federacije, odnosno zakonom kantona', čl. 27); čl. 1 has no such words. So the list gives way (`yields`), and čl. 110 st. 2, which sends to
the procedure law, sends to it with its čl. 1. That čl. 1 also takes in a special law of the state is an inference from its open words.

**Controls.** Without the clause the conflict would be genuine (`conflict_without_clause`). If čl. 110 st. 2 instead took over the list, so that the association acts only through someone on it, nothing would collide either (`no_collision_if_list_taken_over`). In other
cases the list stands (`list_kept`).
-/

namespace BihLaw.Findings.Bih3931

open BihLaw

/-- A natural person's civil claim, brought in their name by someone else. -/
structure Claim where
  /-- the day, YYYYMMDD -/
  day : Nat
  /-- a claim under čl. 110 or 112 of the state law against a controller or processor, for a breach of that law -/
  dataClaim : Bool
  /-- the representative is a non-profit body, organisation or association founded under the law, for aims of public interest, and active in the protection of data subjects (čl. 111) -/
  qualifiedBody : Bool
  /-- the person has authorised it -/
  authorised : Bool
  /-- the representative is on the list of the procedure law -/
  onList : Bool
  deriving Repr

/-- Whether the representative itself takes the steps in the proceedings: `true`, it does. -/
abbrev Acts := Bool

def procedureLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o parničnom postupku",
    gazette := "Službene novine Federacije BiH 53/03, 73/05, 19/06, 98/15", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Procedure law čl. 301 st. 1 (quoted above), the list read as closed. Compliant: only someone on the list acts. `yields`: čl. 1, 'ako posebnim zakonom nije' provided otherwise; for these claims the state law is such a law. -/
def closedList : Norm Claim Acts :=
  { source := procedureLaw "čl. 301 st. 1"
    scope := fun _ => True
    yields := fun src => src.act = "Zakon o zaštiti ličnih podataka"
    deontic := .duty fun s c => c = true → s.onList = true }

/-- State law čl. 111 with čl. 110 (quoted above); applied since October 2025 (čl. 120). -/
def bodyMay : Norm Claim Acts :=
  { source := dataLaw "čl. 111, čl. 110"
    scope := fun s => 20251005 ≤ s.day ∧ s.dataClaim = true ∧ s.qualifiedBody = true ∧ s.authorised = true
    deontic := .permission fun _ c => c = true }

theorem settled : Settled bodyMay closedList := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- The procedure law gives way to the state law's special rule, so the pair is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict bodyMay closedList :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- Outside these claims, or for a body that does not meet čl. 111, only the list governs. -/
theorem list_kept (s : Claim) (h : s.dataClaim = false ∨ s.qualifiedBody = false) : closedList.applies s ∧ ¬ bodyMay.applies s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, fun ha => ?_⟩
  cases h with
  | inl h => exact Bool.noConfusion (h.symm.trans ha.1.2.1)
  | inr h => exact Bool.noConfusion (h.symm.trans ha.1.2.2.1)

/-- June 2026: an association for the protection of privacy, authorised by a person, sues a controller for damages in that person's name. -/
def witness : Claim := { day := 20260601, dataClaim := true, qualifiedBody := true, authorised := true, onList := false }

/-- Without the clause of čl. 1 the conflict would be genuine. -/
theorem conflict_without_clause : GenuineConflict bodyMay { closedList with yields := fun _ => False } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl,
    fun h => Bool.noConfusion (h rfl)⟩, unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The other reading: čl. 110 st. 2 takes over the list, and the body itself acts only if it is on it. -/
def bodyMayWithinList : Norm Claim Acts :=
  { bodyMay with deontic := .permission fun s c => c = true ∧ s.onList = true }

theorem no_collision_if_list_taken_over (s : Claim) : ¬ Collide bodyMayWithinList closedList s := by
  intro ⟨_, _, _, ha, hn⟩
  exact hn fun _ => ha.2

end BihLaw.Findings.Bih3931
