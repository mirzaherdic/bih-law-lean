import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0717, cross-check (MH-1118)

Second formalization, written without reading `BihLaw.Findings.Bih0717` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-zenicko-dobojski/zakon-o-unutrasnjim-poslovima-zenicko-dobojskog-kantona/` (13/18 with 6/19, 22/19,
21/20, 10/21 and 8/23 applied; none of them touched čl. 45 to 51).

**The law.** Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona:

* čl. 46: "Policijski komesar disciplinski odgovara za sljedeće povrede službene dužnosti: … e) sprečavanje,
  izbjegavanje, ometanje ili na drugi način odgađanje provođenja internog ili disciplinskog postupaka protiv državnog
  službenika, policijskog službenika ili namještenika; …".
* čl. 47 st. 1: "Policijski komesar odgovara za povrede službene dužnosti koje nastaju kao rezultat njegove krivice."
* čl. 50 st. 1: "Za povrede službene dužnosti iz člana 46. ovog zakona mogu se izreći sljedeće disciplinske sankcije:
  a) pismena opomena; b) novčana kazna u iznosu do 40% osnovne plaće na period do šest mjeseci; c) prestanak radnog
  odnosa."
* čl. 50 st. 3: "Pismena opomena se izriče za povredu službene dužnosti iz člana 46. tačka e) ovog zakona."
* čl. 50 st. 4: "Disciplinska sankcija prestanak radnog odnosa izriče se u slučaju kada se ocijeni da su izvršene
  povrede službene dužnosti izazvale teže posljedice za sigurnost u Kantonu i da je prestanak radnog odnosa jedina
  odgovarajuća disciplinska sankcija za nastale posljedice."

**Readings.**

* The gazette numbers the paragraphs (1), (3), (4). Nothing shows that a paragraph on the missing (2) was lost.
* St. 3 and 4 say "izriče se" (is imposed), against "mogu se izreći" in st. 1: each fixes the sanction in its case.
* The situation is a procedure for one breach, so one sanction is chosen for it. Imposing both would not honour st. 4
  either: its case is that termination is the "jedina odgovarajuća" (only adequate) sanction.
* St. 4 speaks of "povrede službene dužnosti" without excluding tač. e; st. 3 does not say that it holds only for
  breaches without serious consequences. The conditions cross: st. 3 also takes breaches of tač. e that nobody has
  assessed so, st. 4 also takes the other breaches of čl. 46.
* Whether the consequences are "teže" and termination is the only adequate sanction is for the disciplinary commission
  (čl. 48 st. 1) to assess: two open terms. The theorem holds if it assesses so.
-/

namespace BihLaw.Findings.Bih0717CrossCheck

open BihLaw

/-- The breach established: that of čl. 46 tač. e, or one of another item. -/
inductive Povreda where
  | tackaE
  | drugaTacka
  deriving Repr, DecidableEq

/-- A disciplinary procedure under čl. 45 to 51 for one breach, at the point of choosing the sanction. -/
structure Situation where
  /-- the person answerable is the police commissioner (čl. 46) -/
  policijskiKomesar : Bool
  /-- the breach is established, as a result of the commissioner's fault (čl. 46, 47 st. 1) -/
  utvrdjenaKrivicom : Bool
  /-- which breach -/
  povreda : Povreda
  /-- the competent body has made an assessment of the consequences and the adequate sanction ("kada se ocijeni"); what
  it assessed is in the open terms -/
  ocjenaDonesena : Bool
  deriving Repr, DecidableEq

/-- The sanction imposed for the breach (čl. 50 st. 1). -/
inductive Sankcija where
  | pismenaOpomena
  | novcanaKazna
  | prestanakRadnogOdnosa
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23", article }

/-- "izazvale teže posljedice za sigurnost u Kantonu". -/
def tezePosljedice : OpenTerm Situation :=
  { term := "teže posljedice za sigurnost u Kantonu",
    source := src "čl. 50 st. 4",
    decidedBy := "disciplinska komisija (čl. 48 st. 1)",
    why := "the law gives no measure of when consequences for security are serious; st. 4 leaves it to an assessment" }

/-- "da je prestanak radnog odnosa jedina odgovarajuća disciplinska sankcija za nastale posljedice". -/
def jedinaOdgovarajuca : OpenTerm Situation :=
  { term := "jedina odgovarajuća disciplinska sankcija za nastale posljedice",
    source := src "čl. 50 st. 4",
    decidedBy := "disciplinska komisija (čl. 48 st. 1)",
    why := "the adequacy of a sanction is a value judgement on the consequences of the single case" }

/-- Čl. 50 st. 3: for the commissioner's established breach of čl. 46 tač. e "pismena opomena se izriče". -/
def stav3 : Norm Situation Sankcija :=
  { source := src "čl. 50 st. 3",
    scope := fun s => s.policijskiKomesar = true ∧ s.utvrdjenaKrivicom = true ∧ s.povreda = .tackaE,
    deontic := .duty fun _ c => c = .pismenaOpomena }

/-- Čl. 50 st. 4: for the commissioner's established breach of any item of čl. 46, "kada se ocijeni" that it caused
serious consequences and that termination is the only adequate sanction, "prestanak radnog odnosa izriče se". -/
def stav4 : Norm Situation Sankcija :=
  { source := src "čl. 50 st. 4",
    scope := fun s => s.policijskiKomesar = true ∧ s.utvrdjenaKrivicom = true ∧ s.ocjenaDonesena = true ∧
      tezePosljedice.Holds s ∧ jedinaOdgovarajuca.Holds s,
    deontic := .duty fun _ c => c = .prestanakRadnogOdnosa }

/-- The commissioner obstructed a disciplinary procedure against an officer; the commission has assessed the
consequences. -/
def ometanje : Situation := ⟨true, true, .tackaE, true⟩

/-- Another breach of čl. 46 (for instance tač. h, abuse of office), assessed. -/
def drugaPovreda : Situation := ⟨true, true, .drugaTacka, true⟩

/-- If the commission assesses that the obstruction caused serious consequences for security in the canton and that
termination is the only adequate sanction, st. 3 requires a written warning and st. 4 termination. Neither paragraph
is narrower: st. 3 also takes a breach of tač. e without such an assessment. That st. 4 also takes other breaches is
used as the hypothesis `h'` (that some other breach can be assessed so); without it st. 4 could not be told from a
special rule for tač. e alone. -/
theorem conflict (h : Determined [tezePosljedice, jedinaOdgovarajuca] ometanje)
    (h' : Determined [tezePosljedice, jedinaOdgovarajuca] drugaPovreda) : GenuineConflict stav3 stav4 := by
  have h1 := h _ (List.Mem.head _)
  have h2 := h _ (List.Mem.tail _ (List.Mem.head _))
  have h1' := h' _ (List.Mem.head _)
  have h2' := h' _ (List.Mem.tail _ (List.Mem.head _))
  refine ⟨ometanje, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h1, h2⟩
  · intro c ⟨ha, hb⟩
    exact Sankcija.noConfusion (Eq.trans (Eq.symm ha) hb)
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, true, .tackaE, false⟩) ⟨rfl, rfl, rfl⟩ ?_)
      (not_moreSpecific_of (t := drugaPovreda) ⟨rfl, rfl, rfl, h1', h2'⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h
      exact Bool.noConfusion h.2.2.1
    · intro h
      exact Povreda.noConfusion h.2.2

end BihLaw.Findings.Bih0717CrossCheck
