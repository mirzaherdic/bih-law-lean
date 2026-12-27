import BihLaw.Defeasible

/-!
# BIH-3292, second formalization (MH-2423)

Written from the claim and the articles, before the first module was opened.

ŽZH čl. 97 st. 1 lets the employer dismiss without notice for a serious breach; čl. 103 st. 1 forbids dismissing a union representative
whose union is organised for the canton, in office and for six months after, 'bez prethodne suglasnosti županijskog ministra', so with
that consent the dismissal is allowed. FBiH čl. 103 st. 1 forbids it 'bez prethodne saglasnosti federalnog ministarstva nadležnog za
rad'; a court decision may replace a refused consent (st. 3).

**Čl. 1 of both laws** ('ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno') is read as reaching special laws and
treaties, not the other general labour law: the federal law writes 'propisom kantona' where it gives way to a canton (čl. 33, 40, 53,
63, 81) and orders the cantons to align their regulations with it (čl. 181); the cantonal law names the federal labour law where it
means it (čl. 160). It is an exception to both norms. If each law yielded to the other the conflict would stand
(`conflict_if_both_yield`).
-/

namespace BihLaw.Findings.Bih3292CrossCheck

/-- An employer in the canton wants to dismiss a worker. -/
structure Case where
  /-- 'ovlašteni predstavnik sindikata organiziranog kod poslodavca' (čl. 103 st. 2 of both) -/
  unionRepresentative : Bool
  /-- 'čiji sindikat je organiziran za područje Županije' (ŽZH čl. 103 st. 1) -/
  unionForCanton : Bool
  inOffice : Bool
  /-- Months since the office ended, when it has ended. -/
  monthsSinceOffice : Nat
  /-- The canton's minister of labour consented beforehand. -/
  cantonConsent : Bool
  /-- The federal ministry of labour consented beforehand. -/
  federalConsent : Bool
  /-- A court decision replaced the federal consent (FBiH čl. 103 st. 3). -/
  courtReplaced : Bool
  /-- Days since the employer learned of the breach, and since the breach (čl. 100). -/
  daysSinceKnown : Nat
  daysSinceBreach : Nat
  /-- The worker could answer the charge (čl. 101). -/
  heard : Bool
  /-- Another provision of the law forbids the dismissal (pregnancy, čl. 98, …). -/
  otherBan : Bool
  /-- Chapter XI does not apply to a director (čl. 27 st. 4). -/
  director : Bool
  specialLaw : Bool

inductive Act where
  | dismiss
  | keep
  deriving DecidableEq

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: 'ako drugim zakonom ili međunarodnim ugovorom … nije drukčije određeno'. A special law or a treaty regulates
the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

def directorRule (src : Source) : Exception Case := { source := src, holds := fun s => s.director = true }

/-- The breach that allows dismissal without notice. -/
def seriousBreach : OpenTerm Case :=
  { term := "teži prijestup ili … težu povredu radnih obveza iz ugovora o radu, a koji su takve prirode da ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos"
    source := zzhSrc "čl. 97 st. 1"
    decidedBy := "the employer, and the court in a dispute on the dismissal"
    why := "whether a breach is that serious is a judgment on the facts" }

/-- Čl. 103 st. 1: the time of the protection. -/
def Protected (s : Case) : Prop :=
  s.unionRepresentative = true ∧ (s.inOffice = true ∨ s.monthsSinceOffice ≤ 6)

/-- ŽZH čl. 97 st. 1 with čl. 100, 101 and 103 st. 1: a serious breach, within 60 days of knowing and a year of the breach, the worker
heard; for a protected representative of a union organised for the canton, the minister's prior consent. -/
def cantonal : Norm Case Act :=
  { source := zzhSrc "čl. 97 st. 1, čl. 103 st. 1"
    scope := fun s => seriousBreach.Holds s ∧ s.daysSinceKnown ≤ 60 ∧ s.daysSinceBreach ≤ 365 ∧ s.heard = true ∧
      Protected s ∧ s.unionForCanton = true ∧ s.cantonConsent = true
    exceptions := [specialLaw (zzhSrc "čl. 1"), directorRule (zzhSrc "čl. 27 st. 4"),
      { source := zzhSrc "čl. 98", holds := fun s => s.otherBan = true }]
    deontic := .permission fun _ c => c = .dismiss }

/-- FBiH čl. 103 st. 1 and 3: a protected representative, and neither the federal ministry's consent nor the court decision that replaces
it. The union's territory is no condition. -/
def federal : Norm Case Act :=
  { source := fbihSrc "čl. 103 st. 1"
    scope := fun s => Protected s ∧ s.federalConsent = false
    exceptions := [specialLaw (fbihSrc "čl. 1"), directorRule (fbihSrc "čl. 27 st. 4"),
      { source := fbihSrc "čl. 103 st. 3", holds := fun s => s.courtReplaced = true }]
    deontic := .duty fun _ c => c ≠ .dismiss }

def witness : Case :=
  { unionRepresentative := true, unionForCanton := true, inOffice := true, monthsSinceOffice := 0, cantonConsent := true,
    federalConsent := false, courtReplaced := false, daysSinceKnown := 20, daysSinceBreach := 30, heard := true, otherBan := false,
    director := false, specialLaw := false }

theorem collision (h : Determined [seriousBreach] witness) : Collide cantonal federal witness := by
  have hb : seriousBreach.Holds witness := h _ (by simp)
  refine ⟨⟨⟨hb, ?_⟩, ?_⟩, ⟨?_, ?_⟩, .dismiss, rfl, fun hn => hn rfl⟩
  · simp [Protected, witness]
  · simp [cantonal, specialLaw, directorRule, witness]
  · simp [federal, Protected, witness]
  · simp [federal, specialLaw, directorRule, witness]

/-- A union representative in office at a company in Ljubuški, whose union is organised for the canton, commits a serious breach. The
employer hears them, gets the cantonal minister's consent and dismisses them on the twentieth day. The cantonal law allows it; the
federal law forbids it, since the federal ministry was not asked. -/
theorem conflict (h : Determined [seriousBreach] witness) : GenuineConflict cantonal federal :=
  ⟨witness, collision h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the federal ministry's consent, or the court decision in its place, nothing collides. -/
theorem no_collision_if_federal_consent (s : Case) (h : s.federalConsent = true ∨ s.courtReplaced = true) :
    ¬ Collide cantonal federal s := by
  intro ⟨_, hb, _⟩
  rcases h with h | h
  · exact Bool.noConfusion (Eq.trans (Eq.symm h) hb.1.2)
  · exact hb.2 { source := fbihSrc "čl. 103 st. 3", holds := fun s => s.courtReplaced = true } (by simp [federal]) h

/-- Control: if 'drugi zakon' in čl. 1 reached the other labour law in both laws, neither would be settled over the other. -/
theorem conflict_if_both_yield (h : Determined [seriousBreach] witness) :
    GenuineConflict { cantonal with yields := fun _ => True } { federal with yields := fun _ => True } :=
  ⟨witness, collision h, fun h => h.2 .express (Or.inl trivial), fun h => h.2 .express (Or.inl trivial)⟩

end BihLaw.Findings.Bih3292CrossCheck
