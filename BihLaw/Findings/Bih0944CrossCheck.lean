import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0944, cross-check (MH-1202)

Second formalization, written without reading `BihLaw.Findings.Bih0944` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-tuzlanski/zakon-o-uvjetima-i-postupku-legalizacije-bespravno-izgradjenih-gradjevina/` (whole act),
`corpus/fbih/zakon-o-upravnom-postupku/` (čl. 1, 2, 12, 13, 142–146) and
`corpus/fbih/zakon-o-upravnim-sporovima/` (čl. 8, 9, 17, 18).

**The law.**

* TK law on legalisation čl. 15 st. 1: an applicant for the 'rješenje o naknadnom odobrenju za građenje' without proof of
  title "obvezan je umjesto toga podnijeti dokaz da je pred sudom ili drugim nadležnim organom pokrenut postupak u kome
  će se utvrditi njegovo pravo vlasništva ili pravo korištenja zemljišta radi građenja, odnosno prava građenja"; st. 2:
  "Postupak po zahtjevu za donošenje rješenja o naknadnom odobrenju za građenje će se prekinuti dok se postupak iz stavka
  (1) ovog članka ne okonča pravomoćnom odlukom."
* ZUP (FBiH) čl. 146 st. 1: "Postupak prekinut zbog rješavanja prethodnog pitanja kod nadležnog organa nastavit će se
  pošto rješenje doneseno o tom pitanju postane konačno."
* ZUP čl. 12: 'konačno u upravnom postupku' is a decision "protiv kojeg se ne može izjaviti redovno pravno sredstvo
  (žalba)"; čl. 13: 'pravomoćno' one "protiv koga se ne može izjaviti žalba niti pokrenuti upravni spor".

**Readings.**

* Both bind: the bodies of čl. 4 of the TK law are those of ZUP čl. 1 st. 1, čl. 13 st. 3 of the TK law itself applies the
  ZUP, a canton may make only 'dopunska pravila … sukladna ovom zakonu' (čl. 1 st. 2), and only a 'poseban federalni zakon'
  may regulate a question otherwise (čl. 2). Čl. 13 st. 3 does not say that čl. 15 gives way, so no `yields` is set.
* The title is a 'prethodno pitanje' (čl. 142 st. 1): a separate legal whole that a court or another body decides. That
  the TK law makes the interruption mandatory (ZUP čl. 143 st. 1: 'kad je to zakonom određeno') does not change when the
  procedure goes on: čl. 146 st. 1 covers every procedure interrupted for a preliminary question.
* Only the case before another *administrative* body is modelled as colliding. čl. 12 defines 'konačno' for a 'rješenje'
  in administrative procedure; for a court's judgment the two moments are not told apart here.
* While an administrative dispute is pending the decision is not yet 'pravomoćno': čl. 13 speaks of a decision against
  which a dispute cannot be started, and one under review by the court has not passed that point. The collision does not
  rest on this: it is there also in the 30 days for the action (`sporOtvoren` covers both).
-/

namespace BihLaw.Findings.Bih0944CrossCheck

open BihLaw

/-- Where the applicant's title is being decided (čl. 15 st. 1: 'pred sudom ili drugim nadležnim organom'). -/
inductive Pred where
  | sud
  | drugiOrgan
  deriving Repr, DecidableEq

/-- An interrupted procedure and the state of the procedure on the title. -/
structure Situation where
  /-- the procedure is on a request for a rješenje o naknadnom odobrenju za građenje (TK čl. 15 st. 1, 2) -/
  zahtjevZaNaknadnoOdobrenje : Bool
  /-- the applicant has proof of ownership, of the right of use for building or of the right to build -/
  imaDokazOPravu : Bool
  /-- the applicant has proved that a procedure on the title was started -/
  pokrenutPostupakOPravu : Bool
  /-- before whom -/
  pred : Pred
  /-- the body conducts an administrative matter under the ZUP (ZUP čl. 1 st. 1; TK čl. 4, čl. 13 st. 3) -/
  organPoZup : Bool
  /-- the procedure was interrupted because of the preliminary question (ZUP čl. 142 st. 1) -/
  prekinutZbogPrethodnogPitanja : Bool
  /-- the decision on the title was made -/
  odlukaDonesena : Bool
  /-- an appeal against it can still be lodged or is pending -/
  zalbaOtvorena : Bool
  /-- an administrative dispute against it can still be started or is pending -/
  sporOtvoren : Bool
  /-- a special federal law regulates the question otherwise (ZUP čl. 2) -/
  posebanFederalniZakon : Bool
  deriving Repr, DecidableEq

/-- ZUP čl. 12: no regular remedy (appeal) lies any more. -/
def Konacna (s : Situation) : Prop := s.odlukaDonesena = true ∧ s.zalbaOtvorena = false

/-- ZUP čl. 13: neither an appeal nor an administrative dispute is open any more. -/
def Pravomocna (s : Situation) : Prop := Konacna s ∧ s.sporOtvoren = false

/-- What the body does with the interrupted procedure. -/
inductive Postupanje where
  | ostajePrekinut
  | nastavlja
  deriving Repr, DecidableEq

def srcTk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
    gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article }

def srcZup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- TK čl. 15 st. 2 with st. 1: a request for the subsequent building permit, no proof of title, a procedure on the title
started before a court or another body and not yet ended 'pravomoćnom odlukom': the procedure 'će se prekinuti dok'. -/
def tk15 : Norm Situation Postupanje :=
  { source := srcTk "čl. 15 st. 2",
    scope := fun s => s.zahtjevZaNaknadnoOdobrenje = true ∧ s.imaDokazOPravu = false ∧
      s.pokrenutPostupakOPravu = true ∧ ¬ Pravomocna s,
    deontic := .duty fun _ c => c = .ostajePrekinut }

/-- ZUP čl. 146 st. 1: a procedure interrupted for a preliminary question before another body 'nastavit će se pošto
rješenje doneseno o tom pitanju postane konačno'. Exception: a special federal law (čl. 2). -/
def zup146 : Norm Situation Postupanje :=
  { source := srcZup "čl. 146 st. 1",
    scope := fun s => s.organPoZup = true ∧ s.prekinutZbogPrethodnogPitanja = true ∧ s.pred = .drugiOrgan ∧ Konacna s,
    exceptions := [{ source := srcZup "čl. 2", holds := fun s => s.posebanFederalniZakon = true }],
    deontic := .duty fun _ c => c = .nastavlja }

/-- Wherever both govern, no handling honours both. -/
theorem collide_of_applies {s : Situation} (h₁ : tk15.applies s) (h₂ : zup146.applies s) : Collide tk15 zup146 s := by
  refine ⟨h₁, h₂, ?_⟩
  intro c hc
  have e₁ : c = .ostajePrekinut := hc.1
  have e₂ : c = .nastavlja := hc.2
  rw [e₁] at e₂
  cases e₂

/-- The other body's decision on the title is final after the appeal; the losing party has gone to court, and the
administrative dispute is pending. -/
def slucaj : Situation := ⟨true, false, true, .drugiOrgan, true, true, true, false, true, false⟩

theorem tk15_slucaj : tk15.applies slucaj :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun h => by cases h.2⟩

theorem zup146_slucaj : zup146.applies slucaj := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  exact Bool.false_ne_true

/-- The owner of a building put up without a permit asks for the subsequent building permit and shows that another
administrative body is deciding on the title to the land; the procedure is interrupted. That body's decision becomes
final, and an administrative dispute against it is open. The ZUP orders the procedure to go on; the cantonal law keeps it
interrupted until the decision is 'pravomoćna'. The laws belong to different legal orders and neither yields. -/
theorem conflict : GenuineConflict tk15 zup146 :=
  ⟨slucaj, collide_of_applies tk15_slucaj zup146_slucaj,
    unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## Consequences and controls -/

/-- Both govern exactly between finality and the end of the administrative dispute. -/
theorem overlap_only_while_dispute_open {s : Situation} (h₁ : tk15.applies s) (h₂ : zup146.applies s) :
    s.sporOtvoren = true := by
  cases h : s.sporOtvoren with
  | true => rfl
  | false => exact absurd ⟨h₂.1.2.2.2, h⟩ h₁.1.2.2.2

/-- Once the decision is 'pravomoćna' there is no collision. -/
theorem no_collision_pravomocna {s : Situation} (h : Pravomocna s) : ¬ Collide tk15 zup146 s :=
  fun hc => hc.1.1.2.2.2 h

/-- When a court decides the title, čl. 146 st. 1 as read here does not collide. -/
theorem no_collision_sud {s : Situation} (h : s.pred = .sud) : ¬ Collide tk15 zup146 s := by
  intro hc
  have h' : s.pred = .drugiOrgan := hc.2.1.1.2.2.1
  rw [h] at h'
  cases h'

/-- A special federal law on the question would remove the collision (ZUP čl. 2). -/
theorem no_collision_posebni_federalni {s : Situation} (h : s.posebanFederalniZakon = true) :
    ¬ Collide tk15 zup146 s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0944CrossCheck
