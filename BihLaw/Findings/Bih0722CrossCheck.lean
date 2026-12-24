import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0722, cross-check (MH-1119)

Second formalization, written without reading `BihLaw.Findings.Bih0722` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the texts in `corpus/`.

**The cantonal law** (Zakon o prostornom uređenju i građenju ZDK 17/23, 12/26):

* čl. 42 st. 5: "Postupak izmjene planskog dokumenta vrši se po postupku i na način predviđen za izradu i donošenje tog
  planskog dokumenta." St. 6: "Izuzetno od stava (5) ovog člana, izmjena planskog dokumenta može se vršiti po
  skraćenom postupku, ako se izmjenom planskog dokumenta bitno ne mijenja osnovna koncepcija prostornog uređenja i
  izgradnje."
* čl. 50 st. 2: the same, "a na osnovu odluke donesene shodno članu 42. ovog zakona". St. 3: "Nosilac pripreme planskog
  dokumenta, u smislu stava (2) ovog člana, podnosi Skupštini Kantona, odnosno gradskom/općinskom vijeću, prijedlog
  izmjene i/ili dopune planskog dokumenta … Ako se radi o planskom dokumentu užeg područja, nosilac pripreme mora
  prethodno pribaviti mišljenje Ministarstva …".
* The ordinary procedure: the draft (nacrt) goes to the Assembly or council (čl. 47 st. 1), which puts it to public
  inspection and debate (st. 2); the proposal is made from the debated draft (čl. 48 st. 1).

**The federal law** (Zakon o prostornom planiranju i korištenju zemljišta 2/06 … 72/24):

* čl. 23 st. 5: "Izmjena planskog dokumenta vrši se po postupku i na način predviđen za izradu i donošenje tog
  dokumenta." St. 1 names whose documents: "Parlament, zakonodavno tijelo kantona ili općinsko vijeće".
* čl. 29 st. 3: "Nakon usvajanja nacrta svaki dokument prostornog uređenja stavlja se na javnu raspravu …".
* čl. 29 st. 2: "Postupak donošenja planskog dokumenta iz nadležnosti kantona utvrdit će kanton svojim propisom."
* čl. 116a: the cantonal assemblies must align their spatial planning laws with this law.

**Readings.**

* čl. 29 st. 2 lets a canton write the procedure for adopting its documents. It does not free amendments from
  čl. 23 st. 5, which ties the amendment to whatever procedure is written for the document itself; the canton's own st. 5
  repeats that rule and st. 6 departs from it ("Izuzetno od stava (5)"). Nor does it touch čl. 29 st. 3 ("svaki
  dokument").
* The shortened procedure is described only by čl. 50 st. 3: decision, opinion for a narrower area, proposal. The
  decision made "shodno članu 42" may order a public debate (čl. 42 st. 2 tač. h). The main theorem uses the text's
  permission to go straight to the proposal; `conflict_with_debate` shows the collision stays if the decision must
  provide a debate, because no draft is adopted first.
* The federal list of planning documents (čl. 6 st. 2) has no "plan parcelacije", which the cantonal list has
  (čl. 24 st. 1 tač. c): the federal duty is not applied to it.
* "bitno ne mijenja osnovna koncepcija" is decided by the body that adopts the amendment: an open term.
-/

namespace BihLaw.Findings.Bih0722CrossCheck

open BihLaw

/-- Who adopts the document (federal čl. 23 st. 1). -/
inductive Donosilac where
  | parlamentFederacije
  | skupstinaKantona
  | vijece
  deriving Repr, DecidableEq

/-- The kinds of planning document (cantonal čl. 24 st. 1; federal čl. 6 st. 2 has all but the last). -/
inductive Vrsta where
  | prostorniPlan
  | urbanistickiPlan
  | zoningPlan
  | regulacioniPlan
  | urbanistickiProjekat
  | planParcelacije
  deriving Repr, DecidableEq

/-- An adopted planning document that is to be changed. -/
structure Situation where
  /-- the document is for an area of Zeničko-dobojski kanton (cantonal čl. 1) -/
  naPodrucjuZDK : Bool
  donosilac : Donosilac
  vrsta : Vrsta
  /-- what is done is an amendment ("izmjena") of an adopted document, not a new one -/
  izmjena : Bool
  /-- "planski dokument užeg područja" (cantonal čl. 50 st. 3) -/
  uzePodrucje : Bool
  deriving Repr, DecidableEq

/-- How the amendment is carried out. -/
structure Conduct where
  /-- the decision to start the amendment (čl. 42 st. 1; čl. 50 st. 2) -/
  odluka : Bool
  /-- the draft is made and adopted by the Assembly or council -/
  nacrtUsvojen : Bool
  /-- a public debate is held -/
  javnaRasprava : Bool
  /-- the Ministry's opinion on conformity with the plan of the wider area -/
  misljenjeMinistarstva : Bool
  /-- the holder of preparation submits the proposal, which is adopted -/
  prijedlog : Bool
  deriving Repr, DecidableEq

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article }

/-- "ako se tom izmjenom i/ili dopunom bitno ne mijenja osnovna koncepcija tog planskog dokumenta" (čl. 50 st. 2; čl. 42
st. 6 in almost the same words). -/
def koncepcija : OpenTerm Situation :=
  { term := "bitno ne mijenja osnovna koncepcija",
    source := zdk "čl. 50 st. 2",
    decidedBy := "Skupština Kantona, odnosno gradsko/općinsko vijeće",
    why := "The law does not say which changes touch the basic concept of a plan substantially." }

/-- Cantonal scope, čl. 42 st. 6 and čl. 50 st. 2: an amendment of a planning document of the canton, a town or a
municipality, which does not substantially change its basic concept. -/
def SkraceniUslovi (s : Situation) : Prop :=
  s.naPodrucjuZDK = true ∧ s.donosilac ≠ .parlamentFederacije ∧ s.izmjena = true ∧ koncepcija.Holds s

/-- čl. 42 st. 6 with čl. 50 st. 2–3: on the decision, with the Ministry's opinion for a narrower area, the proposal goes
to the Assembly or council; a draft and a public debate are not among the steps. -/
def skraceniPostupak : Norm Situation Conduct :=
  { source := zdk "čl. 42 st. 6; čl. 50 st. 2–3",
    enacted := 20231125,
    scope := SkraceniUslovi,
    deontic := .permission fun s c =>
      c.odluka = true ∧ c.prijedlog = true ∧ (s.uzePodrucje = true → c.misljenjeMinistarstva = true) }

/-- The same permission read narrowly: the decision made "shodno članu 42" must provide for a public debate
(čl. 42 st. 2 tač. h), so only the draft stage falls away. -/
def skraceniSaRaspravom : Norm Situation Conduct :=
  { skraceniPostupak with
    deontic := .permission fun s c =>
      c.odluka = true ∧ c.prijedlog = true ∧ c.javnaRasprava = true ∧
        (s.uzePodrucje = true → c.misljenjeMinistarstva = true) }

/-- Federal čl. 23 st. 5 with st. 1, čl. 6 st. 2 and čl. 29 st. 3: an amendment of a planning document of any of the three
bodies follows the procedure for making and adopting it: decision (st. 1), adopted draft and, after it, public debate
(čl. 29 st. 3), proposal and adoption. -/
def istiPostupak : Norm Situation Conduct :=
  { source := fbih "čl. 23 st. 5",
    enacted := 20060126,
    scope := fun s => s.izmjena = true ∧ s.vrsta ≠ .planParcelacije,
    deontic := .duty fun _ c =>
      c.odluka = true ∧ c.nacrtUsvojen = true ∧ c.javnaRasprava = true ∧ c.prijedlog = true }

/-- The witness: an amendment of a municipality's spatial plan. -/
def witness : Situation := ⟨true, .vijece, .prostorniPlan, true, true⟩

theorem unsettled : ¬ Settled skraceniPostupak istiPostupak ∧ ¬ Settled istiPostupak skraceniPostupak :=
  unsettled_of_order_ne (by simp [skraceniPostupak, istiPostupak, zdk, fbih]) (fun h => h) (fun h => h)

/-- A municipal council in the canton amends the municipality's spatial plan, and the change does not substantially alter
the plan's basic concept (as the council determines). The cantonal law lets the holder of preparation, on the decision
and with the Ministry's opinion, submit the proposal at once; the federal law requires the procedure of the plan itself,
with an adopted draft and a public debate. -/
theorem conflict (h : Determined [koncepcija] witness) : GenuineConflict skraceniPostupak istiPostupak := by
  have hk : koncepcija.Holds witness := h _ (List.mem_singleton.2 rfl)
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, hk⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩
  · exact ⟨⟨true, false, false, true, true⟩, ⟨rfl, rfl, fun _ => rfl⟩, fun hc => Bool.noConfusion hc.2.1⟩

/-- The collision does not rest on the missing debate alone: if the shortened procedure must include a public debate, it
still lets the amendment pass without an adopted draft. -/
theorem conflict_with_debate (h : Determined [koncepcija] witness) :
    GenuineConflict skraceniSaRaspravom istiPostupak := by
  have hk : koncepcija.Holds witness := h _ (List.mem_singleton.2 rfl)
  refine ⟨witness, ⟨?_, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [skraceniSaRaspravom, skraceniPostupak, istiPostupak, zdk, fbih])
      (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, hk⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩
  · exact ⟨⟨true, false, true, true, true⟩, ⟨rfl, rfl, rfl, fun _ => rfl⟩, fun hc => Bool.noConfusion hc.2.1⟩

end BihLaw.Findings.Bih0722CrossCheck
