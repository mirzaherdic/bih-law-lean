import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0077, cross-check (MH-314)

Second formalization, written without reading `BihLaw.Findings.Bih0077` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/state/zakon-o-javnim-nabavkama/` (39/14 with 59/22 and 50/24 applied; čl. 45 st. 5 to 9 as
replaced and added by 59/22 čl. 25; čl. 68 st. 1 unchanged since 39/14).

**The law.** Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24):

* čl. 45 st. 5: "Ugovorni organ može na period od 12 mjeseci isključiti iz učešća u postupku nabavke
  kandidata/ponuđača koji se nađe u bilo kojoj od sljedećih situacija: … d) ako je kandidat/ponuđač
  lažno prikazao činjenice pri dostavljanju podataka potrebnih za provjeru kvalifikacionih i/ili
  kriterija za dodjelu ugovora, ako je prikrio takve informacije ili nije u stanju priložiti popratne
  dokumente;" (a, b, c, e are the other grounds).
* čl. 45 st. 7: a candidate/tenderer "kod kojeg su ostvarene osnove za isključenje iz člana 45. stav
  (5)" may submit evidence of measures it took "kako bi dokazao svoju pouzdanost bez obzira na
  postojanje relevantne osnove za isključenje" (damages paid, cooperation with investigators,
  technical, organisational and staff measures).
* čl. 45 st. 8: "Mjere koje je preduzeo kandidat/ponuđač ocjenjuju se uzimajući u obzir težinu i
  posebne okolnosti djela ili propusta, … Ugovorni organ neće isključiti kandidata/ponuđača iz
  postupka javne nabavke ako je ocijenjeno da su preduzete mjere primjerene."
* čl. 45 st. 9: one barred by a final judgment from procurement "nema pravo korištenja mogućnosti iz
  stava (7)" until the bar ends.
* čl. 68 st. 1: "Ugovorni organ odbacuje zahtjev za učešće ili ponudu ako kandidat/ponuđač nije
  dostavio tražene dokaze ili je dostavio nepotpune dokaze ili je lažno predstavio informacije koje
  su dokaz ispunjavanja uslova iz čl. 45. do 51. ovog zakona;"

**The collision.** In an open procedure a tenderer states in its tender a turnover it did not have
(čl. 47, economic standing): it "lažno prikazao činjenice pri dostavljanju podataka potrebnih za
provjeru kvalifikacionih … kriterija" (čl. 45 st. 5 tač. d) and "lažno predstavio informacije koje su
dokaz ispunjavanja uslova iz čl. 45. do 51." (čl. 68 st. 1). It is under no judicial bar. It submits
evidence of measures (st. 7: it dismissed the staff responsible, changed its internal controls) and
the contracting authority judges them adequate. St. 8 forbids excluding it from the procedure; čl. 68
st. 1 orders its tender rejected. Same act, crossing scopes, no priority clause: genuine (`conflict`),
**if** the authority determines the measures adequate (`OpenTerm`).

**Readings.**

* Rejecting the tender is excluding the tenderer from the procedure. The law excludes by rejecting:
  for the mandatory grounds čl. 45 st. 1 says "dužan je odbaciti zahtjev za učešće ili ponudu"; st. 5
  says "isključiti iz učešća u postupku nabavke", and st. 8 "neće isključiti … iz postupka javne
  nabavke". A tenderer whose tender is rejected takes no further part in the procedure. Read as two
  different acts (exclusion only the 12-month bar, rejection only the tender), the authority could
  reject the tender without "excluding" and there would be no collision.
* Ground d applies to misrepresentation in the procedure at hand (st. 5 lets the authority exclude
  "iz učešća u postupku nabavke", st. 6 counts the 12 months from its decision), as well as to one in
  an earlier procedure within the 12 months. The second case is outside čl. 68 st. 1, which speaks of
  the request or tender being evaluated; it is used below only to show that st. 8 is not narrower than
  čl. 68 st. 1.
* "ocijenjeno da su preduzete mjere primjerene" is an open term: the authority weighs "težinu i
  posebne okolnosti djela ili propusta", and the law gives no criteria. It is a condition of the act
  and the measures (`Case`), so the same determination serves the witness and the comparison case.
* St. 9 is an exception to st. 8 (`Exception`), not met in the witness.
* St. 8 reaches every ground of st. 5 (a to e); čl. 68 st. 1 also missing and incomplete evidence. So
  neither is narrower and *lex specialis* does not decide; the self-cleaning clause says nothing of
  čl. 68 ("bez obzira na postojanje relevantne osnove za isključenje" in st. 7 speaks of the grounds
  of st. 5, not of čl. 68), so no `overrides`.
-/

namespace BihLaw.Findings.Bih0077CrossCheck

open BihLaw

/-- The tenderer's act or omission and the measures it took (what the authority assesses under
st. 8). -/
structure Case where
  /-- st. 5 tač. d: it misrepresented facts in supplying data needed to check qualification (the
  conditions of čl. 45–51) -/
  misrepresented : Bool
  /-- st. 5 tač. d only: it misrepresented data for the award criteria, concealed such information or
  cannot supply supporting documents (split off after the comparison with the first module: čl. 68
  st. 1 speaks only of information proving the conditions of čl. 45–51) -/
  otherD : Bool
  /-- another ground of st. 5 (tač. a, b, c or e) -/
  otherGround : Bool
  /-- it submitted evidence of measures under st. 7 -/
  measuresSubmitted : Bool
  deriving Repr, DecidableEq

/-- A request to participate or a tender under evaluation, and its author's case. -/
structure Situation where
  case : Case
  /-- the misrepresentation is in the request or tender under evaluation (not in an earlier
  procedure) -/
  inThisTender : Bool
  /-- the tenderer did not submit the evidence required, or submitted incomplete evidence -/
  evidenceMissing : Bool
  /-- st. 9: a final judgment bars it from procurement, the bar still running -/
  judiciallyBarred : Bool
  deriving Repr, DecidableEq

/-- What the authority does with the tenderer in this procedure. -/
structure Conduct where
  /-- rejects its request or tender, i.e. excludes it from the procedure -/
  rejects : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- čl. 45 st. 8: "ocijenjeno da su preduzete mjere primjerene". -/
def adequate : OpenTerm Case :=
  { term := "ocijenjeno da su preduzete mjere primjerene",
    source := src "čl. 45 st. 8",
    decidedBy := "the contracting authority, with reasons (st. 8), under review by the URŽ and the Court of BiH",
    why := "the law only says the measures are assessed 'uzimajući u obzir težinu i posebne okolnosti djela ili propusta'; it gives no criteria" }

/-- čl. 45 st. 9: a tenderer barred by a final judgment cannot rely on st. 7. -/
def barred : Exception Situation :=
  { source := src "čl. 45 st. 9", holds := fun s => s.judiciallyBarred = true }

/-- čl. 45 st. 8 (with st. 5, 7). Conditions: a ground of st. 5 ("osnove za isključenje iz člana 45.
stav (5)", st. 7), evidence of measures submitted (st. 7), and "ocijenjeno da su preduzete mjere
primjerene". Exception: st. 9. Duty: "neće isključiti kandidata/ponuđača iz postupka javne
nabavke". -/
def selfCleaning : Norm Situation Conduct :=
  { source := src "čl. 45 st. 8",
    scope := fun s => (s.case.misrepresented = true ∨ s.case.otherD = true ∨ s.case.otherGround = true) ∧
      s.case.measuresSubmitted = true ∧ adequate.Holds s.case,
    exceptions := [barred],
    deontic := .duty fun _ c => c.rejects = false }

/-- čl. 68 st. 1. Conditions: "nije dostavio tražene dokaze ili je dostavio nepotpune dokaze ili je
lažno predstavio informacije koje su dokaz ispunjavanja uslova iz čl. 45. do 51." in the request or
tender under evaluation. Duty: "odbacuje zahtjev za učešće ili ponudu". -/
def reject : Norm Situation Conduct :=
  { source := src "čl. 68 st. 1",
    scope := fun s => s.evidenceMissing = true ∨
      (s.case.misrepresented = true ∧ s.inThisTender = true),
    deontic := .duty fun _ c => c.rejects = true }

/-- The tenderer's case: a false turnover, measures submitted. -/
def theCase : Case :=
  { misrepresented := true, otherD := false, otherGround := false, measuresSubmitted := true }

/-- The witness: the false turnover is in the tender under evaluation; no judicial bar. -/
def witness : Situation :=
  { case := theCase, inThisTender := true, evidenceMissing := false, judiciallyBarred := false }

/-- The same case seen in a later procedure within the 12 months, whose tender is truthful: st. 8
governs, čl. 68 st. 1 does not. -/
def laterProcedure : Situation :=
  { case := theCase, inThisTender := false, evidenceMissing := false, judiciallyBarred := false }

/-- A tender with evidence missing, by a tenderer with no ground of st. 5: only čl. 68 st. 1. -/
def missingOnly : Situation :=
  { case := { misrepresented := false, otherD := false, otherGround := false, measuresSubmitted := false },
    inThisTender := false, evidenceMissing := true, judiciallyBarred := false }

theorem collide (h : Determined [adequate] theCase) : Collide selfCleaning reject witness := by
  have ha : adequate.Holds theCase := h adequate (List.Mem.head _)
  refine ⟨⟨⟨Or.inl rfl, rfl, ha⟩, ?_⟩, ⟨Or.inr ⟨rfl, rfl⟩, fun e he => by cases he⟩, ?_⟩
  · intro e he
    simp [selfCleaning] at he
    subst he
    simp [barred, witness]
  · intro c ⟨h1, h2⟩
    have h1' : c.rejects = false := h1
    have h2' : c.rejects = true := h2
    rw [h1'] at h2'
    cases h2'

/-- Neither norm is narrower: `laterProcedure` is only under st. 8, `missingOnly` only under čl. 68
st. 1. -/
theorem neither_more_specific (h : Determined [adequate] theCase) :
    ¬ MoreSpecific selfCleaning reject ∧ ¬ MoreSpecific reject selfCleaning := by
  have ha : adequate.Holds theCase := h adequate (List.Mem.head _)
  refine ⟨not_moreSpecific_of (t := laterProcedure) ⟨Or.inl rfl, rfl, ha⟩ ?_,
    not_moreSpecific_of (t := missingOnly) (Or.inl rfl) ?_⟩
  · simp [reject, laterProcedure]
  · intro ⟨h1, _⟩
    simp [missingOnly] at h1

theorem unsettled (h : Determined [adequate] theCase) :
    ¬ Settled selfCleaning reject ∧ ¬ Settled reject selfCleaning :=
  unsettled_within_act_of_incomparable rfl (neither_more_specific h).1 (neither_more_specific h).2
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A tenderer that stated a false turnover in its tender, has no judicial bar and submitted
self-cleaning measures the contracting authority judges adequate: čl. 45 st. 8 forbids excluding
it from the procedure, čl. 68 st. 1 orders its tender rejected. Rests on the authority's
determination that the measures are "primjerene". -/
theorem conflict (h : Determined [adequate] theCase) : GenuineConflict selfCleaning reject :=
  ⟨witness, collide h, unsettled h⟩

end BihLaw.Findings.Bih0077CrossCheck
