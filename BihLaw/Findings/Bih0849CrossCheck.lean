import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0849, cross-check (MH-1151)

Second formalization, written without reading `BihLaw.Findings.Bih0849` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in
`corpus/canton-sarajevo/zakon-o-prostornom-uredjenju-kantona-sarajevo/` and
`corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/`.

**The laws.** Kanton Sarajevo, čl. 39:

* st. 1: "Izmjene i dopune planskog dokumenta vrše se po postupku i na način predviđen za izradu i donošenje tog planskog
  dokumenta."
* st. 2: "Izuzetno od odredbe stava (1) ovog člana, izmjena i dopuna detaljnog planskog dokumenta može se vršiti po
  skraćenom postupku, ako se tom izmjenom i dopunom bitno ne mijenja osnovna koncepcija tog planskog dokumenta, a donosi se
  najkasnije u roku od 90 dana."
* st. 3: "Nosilac pripreme …, u smislu stava (2) ovog člana, po osnovu odluke o pristupanju, podnosi Skupštini Kantona,
  odnosno Gradskom ili općinskom vijeću, prijedlog izmjene i dopune planskog dokumenta …"

The procedure for making a document: decision to begin (čl. 34), preliminary draft and draft (čl. 36), public inspection and
debate on the draft (čl. 37), proposal and adoption (čl. 38).

Federation, čl. 23 st. 5: "Izmjena planskog dokumenta vrši se po postupku i na način predviđen za izradu i donošenje tog
dokumenta."; čl. 29 st. 3: "Nakon usvajanja nacrta svaki dokument prostornog uređenja stavlja se na javnu raspravu …".

**Readings.**

* The federal rules bind cantonal and municipal documents: čl. 23 st. 1 names the cantonal legislature and the municipal
  council, čl. 7 tač. 7 the detailed plans, čl. 29 st. 3 says 'svaki dokument', and čl. 116a orders the cantons to align
  their laws. The law's title ('na nivou Federacije') does not take them out.
* Čl. 29 st. 2 leaves the procedure for adopting a canton's documents to the canton. It does not reach čl. 23 st. 5, which
  ties the amendment to whatever procedure the canton set for making the document.
* The shortened procedure is an exception from st. 1, i.e. from the whole making procedure, and st. 3 leads from the decision
  to begin straight to the proposal. So it allows an amendment without draft and public debate. If one read it as
  shortening time limits only, every stage kept, it would allow nothing the federal rules forbid
  (`no_breach_if_all_stages`); the words 'izuzetno od odredbe stava (1)' would then have little left to except.
* Federal čl. 22 st. 4 lets a detailed plan be amended only five years after adoption; the witness meets it.
* 'Bitno ne mijenja osnovna koncepcija' is an open term.

**Added after the comparison.** The decision to begin has provisions on public debate for an amendment too (čl. 34 st. 2
tač. h), so a debate may be held in the shortened procedure. The conflict with čl. 23 st. 5 does not need it left out
(`conflict_even_with_debate`); `conflict_javna_rasprava` does.
-/

namespace BihLaw.Findings.Bih0849CrossCheck

open BihLaw

inductive Dokument where
  /-- zoning plan, regulacioni plan, urbanistički projekat (KS čl. 17 st. 3) -/
  | detaljni
  | razvojni
  deriving Repr, DecidableEq

/-- An amendment of an adopted planning document in Kanton Sarajevo. -/
structure Situation where
  dokument : Dokument
  /-- full years since the document was adopted (FBiH čl. 22 st. 4) -/
  godinaOdDonosenja : Nat
  deriving Repr, DecidableEq

/-- How the amendment is made: the stages carried out, and the days it took. -/
structure Postupak where
  odlukaOPristupanju : Bool
  prednacrtINacrt : Bool
  javnaRasprava : Bool
  prijedlogDonosiocu : Bool
  dana : Nat
  deriving Repr, DecidableEq

/-- Every stage of the procedure for making the document (KS čl. 34, 36, 37, 38). -/
def Postupak.KaoZaIzradu (c : Postupak) : Prop :=
  c.odlukaOPristupanju = true ∧ c.prednacrtINacrt = true ∧ c.javnaRasprava = true ∧ c.prijedlogDonosiocu = true

def srcKS (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

def srcFBiH (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article }

def koncepcija : OpenTerm Situation :=
  { term := "bitno ne mijenja osnovna koncepcija tog planskog dokumenta"
    source := srcKS "čl. 39 st. 2"
    decidedBy := "the body adopting the document (Skupština Kantona, općinsko vijeće)"
    why := "no article says which change of a plan's basic concept is essential" }

/-- KS čl. 39 st. 2–3: a detailed document, its basic concept not essentially changed: the amendment may be made on the
decision to begin and a proposal to the adopting body, within 90 days. Draft and public debate are not asked for. -/
def skraceniPostupak : Norm Situation Postupak :=
  { source := srcKS "čl. 39 st. 2", enacted := 20170630,
    scope := fun s => s.dokument = .detaljni ∧ koncepcija.Holds s,
    deontic := .permission fun _ c => c.odlukaOPristupanju = true ∧ c.prijedlogDonosiocu = true ∧ c.dana ≤ 90 }

/-- FBiH čl. 23 st. 5: every amendment of a planning document follows the procedure for making it. -/
def istiPostupak : Norm Situation Postupak :=
  { source := srcFBiH "čl. 23 st. 5", enacted := 20060126,
    scope := fun _ => True,
    deontic := .duty fun _ c => c.KaoZaIzradu }

/-- FBiH čl. 29 st. 3: every document goes to public debate after its draft. -/
def javnaRasprava : Norm Situation Postupak :=
  { source := srcFBiH "čl. 29 st. 3", enacted := 20060126,
    scope := fun _ => True,
    deontic := .duty fun _ c => c.javnaRasprava = true }

/-- A regulation plan adopted six years ago. -/
def plan : Situation := ⟨.detaljni, 6⟩

/-- Decision to begin, then the proposal, adopted in 60 days; no draft, no debate. -/
def kratko : Postupak := ⟨true, false, false, true, 60⟩

/-- A regulation plan adopted six years ago is amended without an essential change of its basic concept (open term, a
hypothesis). The cantonal law allows the amendment on a proposal alone; the federal law asks for the procedure by which the
plan was made. The norms are of different legal orders and neither yields. -/
theorem conflict (h : Determined [koncepcija] plan) : GenuineConflict skraceniPostupak istiPostupak :=
  ⟨plan, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    Norm.applies_of_no_exceptions rfl trivial,
    kratko, ⟨rfl, rfl, by decide⟩, fun k => Bool.noConfusion k.2.1⟩,
    unsettled_of_order_ne (fun e => by cases e) (fun h => h) (fun h => h)⟩

/-- The same against the public debate of čl. 29 st. 3. -/
theorem conflict_javna_rasprava (h : Determined [koncepcija] plan) :
    GenuineConflict skraceniPostupak javnaRasprava :=
  ⟨plan, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    Norm.applies_of_no_exceptions rfl trivial,
    kratko, ⟨rfl, rfl, by decide⟩, fun k => Bool.noConfusion k⟩,
    unsettled_of_order_ne (fun e => by cases e) (fun h => h) (fun h => h)⟩

/-- Decision to begin with a public debate, no preliminary draft or draft, then the proposal, adopted in 80 days. -/
def kratkoSaRaspravom : Postupak := ⟨true, false, true, true, 80⟩

/-- Even with a public debate the shortened procedure is not the one provided for making the plan: st. 3 asks only for the
decision and the proposal, not for the preliminary draft and draft of čl. 36. -/
theorem conflict_even_with_debate (h : Determined [koncepcija] plan) :
    GenuineConflict skraceniPostupak istiPostupak :=
  ⟨plan, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.mpr rfl)⟩,
    Norm.applies_of_no_exceptions rfl trivial,
    kratkoSaRaspravom, ⟨rfl, rfl, by decide⟩, fun k => Bool.noConfusion k.2.1⟩,
    unsettled_of_order_ne (fun e => by cases e) (fun h => h) (fun h => h)⟩

/-- Control: a shortened procedure that keeps every stage breaches neither federal rule. -/
theorem no_breach_if_all_stages (c : Postupak) (h : c.KaoZaIzradu) :
    c.KaoZaIzradu ∧ c.javnaRasprava = true := ⟨h, h.2.2.1⟩

end BihLaw.Findings.Bih0849CrossCheck
