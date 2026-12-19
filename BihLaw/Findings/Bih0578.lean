import BihLaw.Defects

/-!
# BIH-0578: the offence of a health institution that ceases its health activity "suprotno odredbi članka 47. Federalnog zakona", an article (of the federal law in force) that has no rule on ceasing an activity

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation), čl. 121 st. 1 tač. 6, original 2003 text that
no amending law changes: "Novčanom kaznom u iznosu od 500 do 2.000 KM, kaznit će se za prekršaj zdravstvena ustanova
ako: … 6. prestane obavljati zdravstvenu djelatnost suprotno odredbi članka 47. Federalnog zakona;". St. 2 fines the
responsible person for the same offence. Formalized in MH-628.

**The reading (dynamic).** The cantonal law does not define 'Federalni zakon' and cites no gazette for it. It is read as
the federal Zakon o zdravstvenoj zaštiti in force: Službene novine Federacije BiH 46/10, 75/13, which ended the
application of the earlier federal law ('prestaje primjena Zakona o zdravstvenoj zaštiti ("Službene novine Federacije
BiH", broj 29/97)', 46/10 čl. 248). The cantonal legislature read the words so when 13/19 čl. 14 changed the reference
in čl. 85 ('sukladno članku 159. Federalnog zakona o zdravstvenoj zaštiti') from '114.' to '159.', the article of 46/10
on foreign specialists. **On the static reading** (the federal law of 2003, 29/97) the reference names an article of a
law that no longer applies; 29/97 is not in `corpus/`, its čl. 47 has not been read, and nothing here is claimed about
it. The theorem below holds on the dynamic reading only.

46/10 čl. 47 (75/13 changes only čl. 53): st. 1 'Dozvoljene su samo one metode i postupci alternativne medicine koji: 1)
ne štete zdravlju; 2) korisnika - pacijenta ne odvraćaju od upotrebe za njega korisnih zdravstvenih usluga; 3) se izvode
u skladu sa priznatim standardima alternativne medicine.' St. 2 'Metode i postupke alternativne medicine mogu obavljati
isključivo zdravstveni radnici koji imaju dozvolu za obavljanje metoda i postupaka alternativne medicine koju izdaje
nadležno kantonalno ministarstvo.' St. 3: the federal minister's rulebook on the conditions and procedure; st. 4: the
cantonal ministry supervises; st. 5: the licence rules of the law apply to those who perform the methods. The federal
rule on an institution ceasing to work is čl. 60 ('Zdravstvena ustanova prestaje sa radom ako: …', st. 2 the owner's
decision or the minister's rješenje).

Modelling choices.
* A situation is an act of a health institution, classified by what the federal articles regulate: ceasing its health
  activity (with or without a ground and decision of 46/10 čl. 60), applying a method of alternative medicine (with the
  three properties of čl. 47 st. 1), or having it performed by a health worker without the licence of čl. 47 st. 2.
* 'suprotno odredbi članka N.' holds of an act when article N has a rule the act breaches (`Breaches`). Čl. 47 st. 1–2
  are breached only by applying a method that fails one of its properties or by an unlicensed performer; st. 3–5
  address the federal minister, the cantonal ministry and the licence rules, and no act of an institution breaches them
  by itself. No cessation of an activity breaches čl. 47.
* The rule's conditions: the actor is a health institution, the act is a cessation of its health activity, and the act
  is contrary to the article cited. Its consequence (the fine) is the conduct.
-/

namespace BihLaw.Findings.Bih0578

open BihLaw

/-- The articles of the federal Zakon o zdravstvenoj zaštiti 46/10 in question. -/
inductive FedArticle where
  /-- čl. 47 (alternative medicine), the article tač. 6 cites -/
  | art47
  /-- čl. 60 (when a health institution ceases to work), as a control -/
  | art60
  deriving DecidableEq

/-- The acts of a health institution the two articles regulate. -/
inductive Act where
  /-- It ceases its health activity; `grounded`: on a ground of 46/10 čl. 60 st. 1 and by the decision of its st. 2. -/
  | ceases (grounded : Bool)
  /-- It applies a method of alternative medicine that harms health, turns the patient away from useful health
  services, or is not performed to the recognised standards (46/10 čl. 47 st. 1 tač. 1–3, each `true` if it fails). -/
  | appliesAltMethod (harmful dissuades nonstandard : Bool)
  /-- A method of alternative medicine is performed by a health worker without the cantonal licence (čl. 47 st. 2). -/
  | unlicensedAltMethod

/-- Whether an act is contrary to the article: the article has a rule the act breaches. -/
def Breaches : FedArticle → Act → Prop
  | .art47, .appliesAltMethod h d n => h = true ∨ d = true ∨ n = true
  | .art47, .unlicensedAltMethod => True
  | .art47, .ceases _ => False
  | .art60, .ceases g => g = false
  | .art60, _ => False

/-- Whether the act is a cessation of the institution's health activity. -/
def Act.isCessation : Act → Prop
  | .ceases _ => True
  | _ => False

/-- An act, and whether its actor is a health institution. -/
structure Situation where
  /-- "zdravstvena ustanova" -/
  institution : Bool
  act : Act

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

/-- čl. 121 st. 1 tač. 6 (quoted above), with the federal article it cites as a parameter: `offence .art47` is the
rule as written, on the dynamic reading.

Conditions encoded: the actor is a health institution; the act is a cessation of its health activity ("prestane
obavljati zdravstvenu djelatnost"); the act is contrary to the cited article ("suprotno odredbi članka 47. Federalnog
zakona"). No exception is written elsewhere. Conduct: whether the institution is fined ("kaznit će se"). -/
def offence (ref : FedArticle) : Norm Situation Bool :=
  { source := src "čl. 121 st. 1 tač. 6",
    enacted := 20031211,
    scope := fun s => s.institution = true ∧ s.act.isCessation ∧ Breaches ref s.act,
    deontic := .duty fun _ fined => fined = true }

/-- No cessation of a health activity is contrary to 46/10 čl. 47, so the conditions of tač. 6 hold in no situation. -/
theorem defect : DeadRule (offence .art47) := by
  intro ⟨_, a⟩ ⟨_, hc, hb⟩
  cases a with
  | ceases _ => exact hb
  | appliesAltMethod _ _ _ => exact hc
  | unlicensedAltMethod => exact hc

/-- Control: read with the federal article on ceasing to work (46/10 čl. 60), the rule is live: a health institution
that ceases its activity without a ground and decision of čl. 60. -/
theorem repaired_live : ¬ DeadRule (offence .art60) :=
  not_deadRule_of_scope (s := ⟨true, .ceases false⟩) ⟨rfl, trivial, rfl⟩

/-- Control: čl. 47 is not empty: an institution applying a harmful method of alternative medicine breaches it (so the
rule is dead because a cessation cannot breach it, not because nothing can). -/
theorem art47_breachable : Breaches .art47 (.appliesAltMethod true false false) := .inl rfl

end BihLaw.Findings.Bih0578
