import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2029 (rejected): the internal check of a medium-value public investment project is only recommended (FBiH external debt rulebook čl. 4 st. 4), its closing form is asked for with every request (čl. 7 st. 2 tač. d, čl. 12 st. 1 tač. e)

Formalized in MH-1449.

Pravilnik o sadržaju zahtjeva i postupku stvaranja vanjskog duga (Službene novine Federacije BiH 98/25; the text is the Ministry's Word file):
* čl. 4 st. 1: the ministry forms the Commission 'kada u njegovoj nadležnosti postoji projekat u programu javnih investicija koji se predlaže za
  finansiranje vanjskim zaduženjem Federacije';
* čl. 4 st. 4: 'Interna provjera kvaliteta i spremnosti projekata je obavezna za projekte velike vrijednosti, a preporučena za projekte srednje
  vrijednosti.';
* čl. 5 st. 6 tač. b: the ministry's opinion confirms the check 'u slučaju projekata velike vrijednosti, a preporučeno i za projekte srednje
  vrijednosti';
* čl. 7 st. 2 tač. d: 'Ako se zahtjev odnosi na projekat iz programa javnih investicija, podnosilac je obavezan dostaviti i: … Zaključni obrazac
  Komisije za internu provjeru projekata javnih investicija …';
* čl. 12 st. 1 tač. e: a request to use an active loan is allowed 'pod uslovom da: … je priložen Zaključni obrazac Komisije …'; st. 2 asks for the
  documents of čl. 7 st. 1 and 2 with it, so tač. e repeats čl. 7 st. 2 tač. d for that request.

If 'preporučena' leaves the applicant free not to have the check made, the two rules do collide for a medium project (`collide`). They stand in
one act, without a clause on priority. Čl. 4 is, like čl. 7, about projects of the public investment programme for which external debt of the
Federation is sought, and adds the project's value: it is strictly narrower, so *lex specialis* settles the pair for it (`settled`). The act
points the same way: čl. 5 st. 6 tač. b, on another enclosure of the same request, repeats that for medium projects the check is only
recommended. If 'preporučena' gives no such freedom, there is no permission and nothing to collide.

Projects below medium value are not named in čl. 4 st. 4; the form is then asked for by čl. 7 alone (`rest_of_form_rule`). That is odd
drafting, but no norm says the contrary, so it is no conflict.
-/

namespace BihLaw.Findings.Bih2029

/-- The value of the project (čl. 2 st. 3 and 4, by the Uredba on public investments). -/
inductive Value where
  | small
  | medium
  | large
  deriving Repr, DecidableEq

/-- What is asked for (both under the rulebook: čl. 5 and čl. 12). -/
inductive Kind where
  | newDebt
  | activeLoan
  deriving Repr, DecidableEq

structure Request where
  kind : Kind
  /-- The project is in a public investment programme. -/
  inProgramme : Bool
  value : Value
  deriving Repr

structure Conduct where
  /-- The Commission has made the internal check. -/
  checked : Bool
  /-- Its closing form is enclosed. -/
  formEnclosed : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o sadržaju zahtjeva i postupku stvaranja vanjskog duga",
    gazette := "Službene novine Federacije BiH 98/25", article := article }

/-- Čl. 4 st. 4 with st. 1, second limb. Conditions encoded: a project of the programme, of medium value. Allowed: no internal check. -/
def onlyRecommended : Norm Request Conduct :=
  { source := src "čl. 4 st. 4"
    enacted := 20251225
    scope := fun q => q.inProgramme = true ∧ q.value = .medium
    deontic := .permission fun _ c => c.checked = false }

/-- Čl. 7 st. 2 tač. d, with čl. 12 st. 1 tač. e and st. 2. Conditions encoded: a project of the programme, whatever the request and the value.
Compliant: the closing form is enclosed, which needs the check it closes. -/
def formRequired : Norm Request Conduct :=
  { source := src "čl. 7 st. 2 tač. d, čl. 12 st. 1 tač. e"
    enacted := 20251225
    scope := fun q => q.inProgramme = true
    deontic := .duty fun _ c => c.formEnclosed = true ∧ c.checked = true }

/-- The provisions do meet, for either request: a medium project without the check. -/
theorem collide (k : Kind) : Collide onlyRecommended formRequired ⟨k, true, .medium⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨false, false⟩, rfl, fun h => Bool.noConfusion h.1⟩⟩

/-- Čl. 4 st. 4 is strictly narrower (a large project falls only under the form rule); one act, no clause on priority. -/
theorem settled : Settled onlyRecommended formRequired :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨⟨.newDebt, true, .large⟩, rfl, fun h => Value.noConfusion h.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict onlyRecommended formRequired :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

/-- What is left to the form rule: the projects of the programme that are not of medium value. -/
theorem rest_of_form_rule (q : Request) :
    (formRequired.scope q ∧ ¬ onlyRecommended.scope q) ↔ (q.inProgramme = true ∧ q.value ≠ .medium) :=
  ⟨fun ⟨h, n⟩ => ⟨h, fun hv => n ⟨h, hv⟩⟩, fun ⟨h, n⟩ => ⟨h, fun hs => n hs.2⟩⟩

end BihLaw.Findings.Bih2029
