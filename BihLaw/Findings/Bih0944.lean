import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0944: a legalisation procedure suspended until the applicant's title is decided: suspended until a 'pravomoćna' decision (TK Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina čl. 15 st. 2), continued once the decision is 'konačno' (FBiH Zakon o upravnom postupku čl. 146 st. 1)

Tuzlanski kanton: Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina (LEG; Službene novine Tuzlanskog
kantona 3/26, official consolidated text). Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98,
48/99, 61/22, in the unofficial consolidation in `corpus/`). Formalized in MH-902.

* LEG čl. 15 st. 1: "Ukoliko podnositelj zahtjeva za donošenje rješenja o naknadnom odobrenju za građenje ne posjeduje dokaz o
  pravu vlasništva ili pravu korištenja zemljišta radi građenja, odnosno prava građenja, obvezan je umjesto toga podnijeti
  dokaz da je pred sudom ili drugim nadležnim organom pokrenut postupak u kome će se utvrditi njegovo pravo …"
* LEG čl. 15 st. 2: "Postupak po zahtjevu za donošenje rješenja o naknadnom odobrenju za građenje će se prekinuti dok se
  postupak iz stavka (1) ovog članka ne okonča pravomoćnom odlukom."
* ZUP čl. 146 st. 1: "Postupak prekinut zbog rješavanja prethodnog pitanja kod nadležnog organa nastavit će se pošto rješenje
  doneseno o tom pitanju postane konačno."

**The two words.** ZUP čl. 12 calls 'konačno' a decision "protiv kojeg se ne može izjaviti redovno pravno sredstvo (žalba)",
čl. 13 'pravomoćno' one "protiv koga se ne može izjaviti žalba niti pokrenuti upravni spor". Between them lies the time in which
an administrative dispute can be brought or is open. LEG uses both words too (čl. 6 st. 6 'konačno i izvršno', čl. 7 st. 3
'pravomoćnosti').

**Both govern.** The title is a matter another body decides and on which the permit depends, a preliminary question (ZUP čl. 142
st. 1). ZUP čl. 1 st. 1 binds cantonal bodies and municipal services, and LEG čl. 13 st. 3 applies the ZUP in this procedure. That
the suspension is ordered by law (ZUP čl. 143 st. 1, 'kad je to zakonom određeno') takes away the option of čl. 146 st. 2 to go on
earlier; it changes nothing in st. 1.

**Only administrative decisions.** 'Konačno' in the sense of čl. 12 is said of an administrative decision, so a judgment not yet
pravomoćna is no case of čl. 146 st. 1 here (`apart_if_court`).

**Priority.** Two legal orders. The ZUP gives way only to a special *federal* law (čl. 2), written as `yields`; cantonal rules must be
"sukladna ovom zakonu" (čl. 1 st. 2), which says which norm to apply and does not settle the collision. LEG čl. 13 st. 3 ("U postupku
legalizacije … primjenjuju se odredbe Zakona o upravnom postupku") does not say that LEG gives way where it has a rule of its own;
read as if it did, the pair is settled for the ZUP (`settled_if_13_yields`).
-/

namespace BihLaw.Findings.Bih0944

open BihLaw

/-- Who decides on the applicant's right (LEG čl. 15 st. 1: "pred sudom ili drugim nadležnim organom"). -/
inductive Decider where
  | court
  | administrative
  deriving DecidableEq, Repr

/-- How far the procedure on the right has come. -/
inductive Stage where
  /-- no decision yet, or an appeal is possible or open -/
  | open_
  /-- no appeal lies any more, but an administrative dispute can be brought or is open (ZUP čl. 12, not čl. 13) -/
  | final
  /-- neither an appeal nor an administrative dispute lies (ZUP čl. 13); for a court, a judgment that is pravomoćna -/
  | binding
  deriving DecidableEq, Repr

/-- A request for a subsequent building permit. -/
structure Case where
  /-- the applicant has no proof of ownership or of a right to build -/
  noTitleProof : Bool
  /-- the procedure on that right has been started and proved to the body -/
  titleProcedure : Bool
  /-- the legalisation procedure stands suspended for that question -/
  suspended : Bool
  decider : Decider
  stage : Stage
  deriving Repr

/-- What the body does with the suspended procedure. -/
inductive Conduct where
  | keepSuspended
  | resume
  deriving DecidableEq, Repr

def legSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
    gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- LEG čl. 15 st. 2 with st. 1 (quoted above). Conditions encoded: no proof of title, a procedure on the title started, and that
procedure not ended by a pravomoćna decision. Compliant: the legalisation procedure stays suspended. -/
def untilBinding : Norm Case Conduct :=
  { source := legSrc "čl. 15 st. 2",
    scope := fun s => s.noTitleProof = true ∧ s.titleProcedure = true ∧ s.stage ≠ .binding,
    deontic := .duty fun _ c => c = .keepSuspended }

/-- ZUP čl. 146 st. 1 (quoted above). Conditions encoded: the procedure is suspended for a preliminary question before the competent
body, and the decision on it is final: an administrative decision from the moment no appeal lies, any decision once it is
binding. Gives way to a special federal law (čl. 2). Compliant: the procedure is continued. -/
def onceFinal : Norm Case Conduct :=
  { source := zupSrc "čl. 146 st. 1",
    scope := fun s => s.titleProcedure = true ∧ s.suspended = true ∧
      (s.stage = .binding ∨ (s.stage = .final ∧ s.decider = .administrative)),
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun _ c => c = .resume }

/-- The right was decided by an administrative body, the appeal was rejected, and the neighbour has brought an administrative
dispute that is still open. -/
def witness : Case :=
  { noTitleProof := true, titleProcedure := true, suspended := true, decider := .administrative, stage := .final }

theorem unsettled : ¬ Settled untilBinding onceFinal ∧ ¬ Settled onceFinal untilBinding :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)

/-- The witness in words: an owner without proof of title asks for the subsequent permit and proves that an administrative body is
deciding on the right; the legalisation procedure is suspended. That decision becomes final after the appeal, and an
administrative dispute against it is open, so it is not pravomoćna. ZUP čl. 146 st. 1 orders the procedure continued; LEG čl. 15
st. 2 orders it to stay suspended. Two legal orders; the cantonal norm does not give way, and the ZUP gives way only to a
special federal law. -/
theorem conflict : GenuineConflict untilBinding onceFinal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  exact Conduct.noConfusion (h1.symm.trans h2)

/-- Control: where a court decides the right, nothing collides. -/
theorem apart_if_court (s : Case) (h : s.decider = .court) : ¬ Collide untilBinding onceFinal s := by
  intro ⟨ha, hb, _⟩
  rcases hb.1.2.2 with hs | ⟨_, hd⟩
  · exact ha.1.2.2 hs
  · exact Decider.noConfusion (h.symm.trans hd)

/-- Control: once the decision is pravomoćna, LEG no longer asks for the suspension and nothing collides. -/
theorem apart_if_binding (s : Case) (h : s.stage = .binding) : ¬ Collide untilBinding onceFinal s :=
  fun ⟨ha, _, _⟩ => ha.1.2.2 h

/-- LEG čl. 15 st. 2 under the reading **not** taken: čl. 13 st. 3 makes LEG give way to the ZUP. -/
def untilBindingYielding : Norm Case Conduct :=
  { untilBinding with yields := fun src => src.act = "Zakon o upravnom postupku" }

/-- Under that reading the ZUP prevails by an express clause and there is no defect. -/
theorem settled_if_13_yields : Settled onceFinal untilBindingYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact Jurisdiction.noConfusion h.1
    | inr h => exact h.1

end BihLaw.Findings.Bih0944
