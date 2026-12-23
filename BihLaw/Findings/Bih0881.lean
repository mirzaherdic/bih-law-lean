import BihLaw.Defects

/-!
# BIH-0881: the offence of a health institution that ceases its health activity "suprotno odredbi članka 47. federalnog Zakona", an article (of the federal law in force) that has no rule on ceasing an activity

Kanton 10 (Hercegbosanska županija): Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22;
11/05 with 10/22 applied in `corpus/`, not an official consolidation), čl. 127 st. 1 alineja 6, original 2005 text that
10/22 (which touches only čl. 43–46) does not change: "Novčanom kaznom u iznosu od 500 do 2.000 KM, kaznit će se za
prekršaj zdravstvena ustanova ako: … - prestane obavljati zdravstvenu djelatnost suprotno odredbi članka 47. federalnog
Zakona;". St. 2 fines the responsible person for the same offence; st. 3 (private practitioners) does not list the point.
Formalized in MH-831; the same text as the certified BIH-0578 (Županija Posavska čl. 121 st. 1 tač. 6).

**The reading (dynamic).** The act defines the term in čl. 33 st. 1: 'Zakona o zdravstvenoj zaštiti Federacije Bosne i
Hercegovine (u daljem tekstu federalni Zakon)', by title and without a gazette. It is read as the federal law of that
title in force: Službene novine Federacije BiH 46/10, 75/13, which ended the application of the earlier one ('prestaje
primjena Zakona o zdravstvenoj zaštiti ("Službene novine Federacije BiH", broj 29/97)', 46/10 čl. 248). **On the static
reading** (the federal law of 2005, 29/97) the reference names an article of a law that no longer applies; 29/97 is not in
`corpus/`, its čl. 47 has not been read, and nothing here is claimed about it. Unlike Posavski, no amendment of the Kanton
10 law updates a reference to the numbering of 46/10. The theorem holds on the dynamic reading only.

46/10 čl. 47 (75/13 changes only čl. 53): st. 1 'Dozvoljene su samo one metode i postupci alternativne medicine koji: 1)
ne štete zdravlju; 2) korisnika - pacijenta ne odvraćaju od upotrebe za njega korisnih zdravstvenih usluga; 3) se izvode
u skladu sa priznatim standardima alternativne medicine.' St. 2 'Metode i postupke alternativne medicine mogu obavljati
isključivo zdravstveni radnici koji imaju dozvolu …'. St. 3: the federal minister's rulebook; st. 4: the cantonal ministry
supervises; st. 5: the licence rules apply to those who perform the methods. The federal rule on an institution ceasing to
work is čl. 60 ('Zdravstvena ustanova prestaje sa radom ako: …', st. 2 the owner's decision or the minister's rješenje).

Modelling choices.
* A situation is one act of an actor. What the act is and which federal rules it breaches are kept apart: an act is a
  cessation of the health activity, or the application of a method of alternative medicine, or anything else.
* 'suprotno odredbi članka N.' holds of an act when article N has a rule the act breaches (`Contrary`). Čl. 47 st. 1–2
  are breached only by applying a method; st. 3–5 address the federal minister, the cantonal ministry and the licence
  rules. An institution that stops an activity in alternative medicine ceases to apply the methods, which čl. 47 nowhere
  forbids.
-/

namespace BihLaw.Findings.Bih0881

open BihLaw

/-- The articles of the federal Zakon o zdravstvenoj zaštiti 46/10 in question. -/
inductive FedArticle where
  /-- čl. 47 (alternative medicine), the article alineja 6 cites -/
  | art47
  /-- čl. 60 (when a health institution ceases to work), as a control -/
  | art60
  deriving DecidableEq

/-- A method of alternative medicine as it is applied. -/
structure Method where
  /-- čl. 47 st. 1 tač. 1 'ne štete zdravlju' -/
  harmless : Bool
  /-- tač. 2 'korisnika - pacijenta ne odvraćaju od upotrebe za njega korisnih zdravstvenih usluga' -/
  notDissuading : Bool
  /-- tač. 3 'se izvode u skladu sa priznatim standardima alternativne medicine' -/
  toStandards : Bool
  /-- st. 2: performed by a health worker with the licence -/
  licensedPerformer : Bool

/-- What the actor does. -/
inductive Act where
  /-- Ceases its health activity; `ground`: a ground of 46/10 čl. 60 st. 1 exists; `decision`: the decision or rješenje of
  its st. 2 was made. -/
  | ceases (ground decision : Bool)
  /-- Applies a method of alternative medicine. -/
  | applies (m : Method)
  /-- Any other act. -/
  | other

/-- The act is contrary to the article: the article has a rule the act breaches. -/
def Contrary : FedArticle → Act → Prop
  | .art47, .applies m =>
      ¬ (m.harmless = true ∧ m.notDissuading = true ∧ m.toStandards = true ∧ m.licensedPerformer = true)
  | .art60, .ceases g d => ¬ (g = true ∧ d = true)
  | _, _ => False

/-- 'prestane obavljati zdravstvenu djelatnost' -/
def Act.isCessation : Act → Prop
  | .ceases _ _ => True
  | _ => False

/-- An act and whether its actor is a health institution ('zdravstvena ustanova'). -/
structure Situation where
  institution : Bool
  act : Act

/-- čl. 127 st. 1 alineja 6 (quoted above), with the federal article it cites as a parameter: `offence .art47` is the rule
as written, on the dynamic reading.

Conditions encoded: a health institution; it ceases its health activity; the cessation is contrary to the cited article.
No exception is written elsewhere. Conduct: whether the institution is fined ("kaznit će se"). -/
def offence (ref : FedArticle) : Norm Situation Bool :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 127 st. 1 alineja 6" }
    enacted := 20051228
    scope := fun s => s.institution = true ∧ s.act.isCessation ∧ Contrary ref s.act
    deontic := .duty fun _ fined => fined = true }

/-- No cessation of a health activity is contrary to 46/10 čl. 47, so the conditions of alineja 6 hold in no situation. -/
theorem defect : DeadRule (offence .art47) := by
  intro ⟨_, a⟩ ⟨_, hc, hb⟩
  cases a with
  | ceases _ _ => exact hb
  | applies _ => exact hc
  | other => exact hc

/-- Control: read with the federal article on ceasing to work (46/10 čl. 60) the rule is live: an institution that closes
with no ground and no decision. -/
theorem repaired_live : ¬ DeadRule (offence .art60) :=
  not_deadRule_of_scope (s := ⟨true, .ceases false false⟩) ⟨rfl, trivial, fun h => Bool.noConfusion h.1⟩

/-- Control: čl. 47 can be breached (by an unlicensed performer), only not by a cessation. -/
theorem art47_breachable : Contrary .art47 (.applies ⟨true, true, true, false⟩) :=
  fun h => Bool.noConfusion h.2.2.2

end BihLaw.Findings.Bih0881
