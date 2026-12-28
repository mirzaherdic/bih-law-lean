import BihLaw.Defeasible

/-!
# BIH-2960, blind cross-check (MH-2739)

Independent second formalization, from the claim and the corpus text only. The public order law of the Hercegovačko-neretvanski kanton orders a ban on
the activity of a shop owner who repeats one of the listed misdemeanours within a year (čl. 11 st. 2). The misdemeanour law of the Federation leaves the
ban on a natural person to the court ('može'), and only if the court finds that going on with the activity could lead to new misdemeanours (čl. 32 st. 3).

Two things are kept apart: whether the court may leave the ban out (the claim), and whether it may impose it without that finding. What the court found is
a fact of the case, and the claim holds for both answers, so no open term is needed.
-/

namespace BihLaw.Findings.Bih2960CrossCheck

/-- HNK Zakon o javnom redu i miru, at the article given. -/
def zjrm (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article }

/-- FBiH Zakon o prekršajima, at the article given. -/
def zop (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Who is found liable. -/
inductive Offender where
  /-- 'posjednik radnje', a natural person who carries on the activity -/
  | shopOwner
  /-- 'odgovorno lice' in a legal person; čl. 32 st. 1 and 2 of the FBiH law have a rule of their own for it -/
  | responsiblePerson
  | legalPerson
  | other
  deriving DecidableEq

/-- A finding of liability for a public order misdemeanour in the canton. -/
structure Situation where
  offender : Offender
  /-- a misdemeanour of čl. 11 st. 1: čl. 5 st. 4 tač. d, g or h, čl. 7 or čl. 8 -/
  listed : Bool
  /-- months since the earlier listed misdemeanour, if there was one -/
  monthsSinceEarlier : Option Nat
  /-- the court decides, not an authority by a misdemeanour order (čl. 16, čl. 29 st. 3 of the FBiH law) -/
  courtDecides : Bool
  /-- 'vršeći takav poziv, djelatnost ili dužnost' -/
  inTheActivity : Bool
  /-- the court found 'da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u
  budućnosti' -/
  dangerFound : Bool

/-- The decision on the ban: none, or a ban of so many months. -/
inductive Decision where
  | noBan
  | ban (months : Nat)

/-- Čl. 11 st. 2: 'U slučaju ponovljenog prekršaja iz stava (1), u roku od 1 godine, odgovornom licu ili posjedniku radnje, obavezno će se izreći zaštitna
mjera zabrane obavljanja djelatnosti od 3 (tri) mjeseca do 6 (šest) mjeseci.' -/
def canton : Norm Situation Decision where
  source := zjrm "čl. 11 st. 2"
  enacted := 20100108
  scope s := (s.offender = .shopOwner ∨ s.offender = .responsiblePerson) ∧ s.listed = true ∧ ∃ m, s.monthsSinceEarlier = some m ∧ m ≤ 12
  deontic := .duty fun _ c => match c with
    | .noBan => False
    | .ban m => 3 ≤ m ∧ m ≤ 6

/-- Čl. 32 st. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav poziv,
djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje … moglo rezultirati počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od
tri mjeseca do jedne godine'. 'Može' leaves the court free to impose the ban or not; also čl. 29 st. 1, 'Sud može … izreći', and st. 2, by which the ban
lasts only as long as prevention needs. The finding of danger is a condition of the ban, so it stands in the content: without it the court may only leave
the ban out. The responsible person, for whom st. 2 has its own ground, is left out.

A cantonal law may lay down measures only 'u granicama koje određuje ovaj zakon' (čl. 12 st. 2). `overrides`: čl. 113 st. 2, 'U slučaju da su drugi
zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' Across legal orders the clause names the law to apply and does not settle
the pair. -/
def federation : Norm Situation Decision where
  source := zop "čl. 32 st. 3, čl. 12 st. 2, čl. 113 st. 2"
  enacted := 20140814
  scope s := s.offender = .shopOwner ∧ s.courtDecides = true ∧ s.inTheActivity = true
  overrides src := src.rank = .law
  deontic := .permission fun s c => match c with
    | .noBan => True
    | .ban m => s.dangerFound = true ∧ 3 ≤ m ∧ m ≤ 12

/-- The limit in the same paragraph: no ban without the finding, and none outside three months to a year. -/
def federationLimit : Norm Situation Decision :=
  { federation with
    deontic := .duty fun s c => match c with
      | .noBan => True
      | .ban m => s.dangerFound = true ∧ 3 ≤ m ∧ m ≤ 12 }

/-- The owner of a café, a natural person, plays loud music without permission (čl. 5 st. 4 tač. h) twice within eight months; a court decides. -/
def witness (danger : Bool) : Situation :=
  { offender := .shopOwner, listed := true, monthsSinceEarlier := some 8, courtDecides := true, inTheActivity := true, dangerFound := danger }

theorem canton_applies (d : Bool) : canton.applies (witness d) :=
  ⟨⟨Or.inl rfl, rfl, 8, rfl, by decide⟩, by intro e he; cases he⟩

theorem federation_applies (d : Bool) : federation.applies (witness d) :=
  ⟨⟨rfl, rfl, rfl⟩, by intro e he; cases he⟩

/-- Whatever the court finds about the danger, čl. 32 st. 3 lets it leave the ban out and čl. 11 st. 2 does not. -/
theorem conflict_at (d : Bool) : GenuineConflictAt federation canton (witness d) :=
  ⟨⟨federation_applies d, canton_applies d, .noBan, trivial, fun h => h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The café owner who for the second time in eight months plays loud music without permission, before a court that sees no danger of new misdemeanours:
the cantonal law orders a ban of three to six months, the federal law lets the court impose none. -/
theorem conflict : GenuineConflict federation canton := ⟨witness false, conflict_at false⟩

/-- Without the finding the clash is one of two duties: a ban must be imposed, and none may be. This does not rest on the reading of 'može'. -/
theorem conflict_without_danger : GenuineConflict canton federationLimit := by
  refine ⟨witness false, ⟨canton_applies false, federation_applies false, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  rintro (_ | m) ⟨h1, h2⟩
  · exact h1
  · exact absurd h2.1 (by decide)

/-- Control: if 'može' only named the power, which another law may turn into a duty, a court that finds the danger honours both with a ban of three
months. The conflict without the finding stays (`conflict_without_danger`). -/
theorem no_collision_if_power_and_danger (s : Situation) (h : s.dangerFound = true) : ¬ Collide canton federationLimit s := by
  rintro ⟨_, _, hn⟩
  exact hn (.ban 3) ⟨by simp, h, by simp⟩

end BihLaw.Findings.Bih2960CrossCheck
