import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0318: Pending criminal proceedings as a bar to applying for a post in an RS public secondary school

The law bars a person against whom criminal proceedings are pending only for the offences it lists (Zakon o srednjem
obrazovanju i vaspitanju čl. 102 st. 4, with čl. 104 st. 1); the hiring rulebook also bars, at the application stage,
a candidate against whom proceedings are pending for offences of child abuse and of other violence against a child or
minor (Правилник о поступку за пријем у радни однос у средњој школи 24/19, čl. 5 st. 1 tač. 6).

Formalized in MH-586 (candidate of MH-146; the RS Krivični zakonik ingested in part in MH-584).

Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26; the
amending acts applied by hand; čl. 102 st. 4 as replaced by 55/23), GLAVA IX - RADNICI ŠKOLE. čl. 102 st. 4: 'Rad u
školi ne može obavljati lice koje je pravosnažnom presudom osuđivano ili ako je protiv njega pokrenut krivični postupak
za krivična djela učinjena protiv službene dužnosti, protiv polnog integriteta, seksualnog zlostavljanja i
iskorištavanja djeteta, falsifikovanje javne isprave, nedozvoljena proizvodnja i promet opojnih droga, omogućavanje
uživanja opojnih droga, niti lice koje se vodi u Registru lica pravosnažno osuđenih za krivična djela seksualne
zloupotrebe i iskorištavanja djece.' čl. 104 st. 1: 'Poslove nastavnika može da obavlja lice koje, osim opštih uslova
utvrđenih opštim propisom o radu, ispunjava i sljedeće posebne uslove: …' (degree, medical certificate, professional
examination). čl. 106 st. 1, čl. 108 st. 2-3: competition, rank list of the candidates 'koji ispunjavaju uslove
konkursa', the director employs the first. čl. 108 st. 5: the minister's rulebook 'o postupku za prijem u radni odnos
u srednjoj školi i načinu bodovanja kriterijuma za prijem'. The law writes the same list for the director (čl. 129
st. 2 tač. 3) and a broader bar, 'protiv koga se vodi krivični postupak', for the founder of a private school (čl. 19
st. 2): where it wants a wider bar it says so.

Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем (Službeni glasnik
Republike Srpske 24/19, made under law čl. 108 st. 5; in force on the eighth day after publication on 22. 3. 2019;
the Ministry's copy; not amended since, so not adapted to 55/23). čl. 5 st. 1: 'Општи услови које кандидат треба да
испуњава приликом пријављивања на јавни конкурс су: … 6) увјерење да против њега није покренут кривични поступак за
дјела учињена против достојанства личности, морала, службене дужности, полног интегритета, злостављања дјетета,
полног и другог насиља над дјететом или малољетним лицем.' čl. 7 st. 2, čl. 20 st. 1: only candidates who meet the
conditions are ranked.

Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17 with its amendments; excerpt in corpus),
GLAVA XVI - KRIVIČNA DJELA PROTIV BRAKA I PORODICE, čl. 187 'Zapuštanje i zlostavljanje djeteta' st. 2: 'Roditelj,
usvojilac, staralac ili drugo lice koje zlostavlja dijete ili ga prinuđava na pretjeran rad …, kazniće se kaznom
zatvora od šest mjeseci do pet godina.' The law's offences against official duty are GLAVA XXV, against sexual
integrity GLAVA XIV, of sexual abuse and exploitation of a child GLAVA XV; forgery of documents and the drug offences
are in none of the chapters ingested, and čl. 187 st. 2, whose elements are abuse of a child in one's care, is neither.

Modelling choices.
* Situation: a candidate for a vacant teacher's post in an RS public secondary school, filled by public competition,
  who meets every other condition of the law and the labour law (one field), and the offence for which criminal
  proceedings are pending against him, if any; conviction and the register as fields. Conduct: whether the school
  employs him on the post through the competition.
* Offences are sorted by the two lists. `childAbuse` is čl. 187 st. 2 (non-sexual abuse of a child): outside each item
  of the law's list, inside the rulebook's 'злостављања дјетета' (the offence's own name). The rulebook's list uses
  chapter names of the former code ('достојанства личности, морала'); only the witness's offence is placed, and every
  offence not placed (`other`) is kept outside the rulebook's list, which can only remove collisions.
* Law čl. 104 st. 1 is read as a permission (as in BIH-0317) and čl. 102 st. 4 as its `Exception`: a person who meets
  the conditions and is not barred may do a teacher's work, so the school may employ him. Read so, the law's bar is a
  list; doubt (1) of the candidate (a minimum the procedure may extend) is not taken: the words 'ne može obavljati
  lice …' set a bar, čl. 108 st. 5 gives the minister procedure and scoring, and the law widens the bar itself where it
  wants (čl. 19 st. 2). A school's own act could add a condition under Zakon o radu čl. 26; that is the field
  `meetsOtherConditions`, true in the witness.
* Rulebook čl. 5 st. 1 tač. 6 with čl. 7 st. 2 and čl. 20 st. 1 and law čl. 108 st. 3: a candidate against whom
  proceedings are pending for a listed offence cannot produce the certificate, is not ranked, and cannot be employed
  through the competition. Encoded as a duty: he is not employed.
* Priority: a bylaw against its law, one legal order; neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0318

/-- The offence for which criminal proceedings are pending, sorted by the two lists. -/
inductive Offence where
  /-- Against official duty (KZ GLAVA XXV). -/
  | officialDuty
  /-- Against sexual integrity (KZ GLAVA XIV). -/
  | sexualIntegrity
  /-- Sexual abuse and exploitation of a child (KZ GLAVA XV). -/
  | sexualAbuseOfChild
  /-- Forgery of a public document. -/
  | forgeryOfPublicDocument
  /-- Unlawful production of and trade in drugs, or enabling the use of drugs. -/
  | drugs
  /-- Non-sexual abuse of a child: KZ čl. 187 st. 2 'Zapuštanje i zlostavljanje djeteta' (GLAVA XVI). -/
  | childAbuse
  /-- Any other offence (not placed; kept outside the rulebook's list). -/
  | other
  deriving DecidableEq, Repr

/-- The offences of law čl. 102 st. 4. -/
def Offence.inLawList : Offence → Bool
  | .officialDuty | .sexualIntegrity | .sexualAbuseOfChild | .forgeryOfPublicDocument | .drugs => true
  | .childAbuse | .other => false

/-- The offences of rulebook čl. 5 st. 1 tač. 6, as far as they are placed here: 'службене дужности, полног
интегритета, злостављања дјетета, полног и другог насиља над дјететом'. -/
def Offence.inRulebookList : Offence → Bool
  | .officialDuty | .sexualIntegrity | .sexualAbuseOfChild | .childAbuse => true
  | .forgeryOfPublicDocument | .drugs | .other => false

/-- A candidate for a vacant teacher's post in an RS public secondary school. -/
structure Candidate where
  /-- A vacant teacher's post in a public secondary school, filled by public competition (law čl. 106 st. 1;
  rulebook čl. 1-2). -/
  vacancyByCompetition : Bool
  /-- He meets the general conditions of Zakon o radu čl. 26 (with the school's own acts) and the special conditions
  of law čl. 104 st. 1. -/
  meetsOtherConditions : Bool
  /-- The offence for which criminal proceedings are pending against him, if any. -/
  pending : Option Offence
  /-- He has a final conviction that law čl. 102 st. 4 names. -/
  convictedBarred : Bool
  /-- He is in the register of persons convicted of sexual abuse and exploitation of children. -/
  inRegister : Bool
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Law čl. 102 st. 4: 'Rad u školi ne može obavljati lice koje je pravosnažnom presudom osuđivano ili ako je protiv
njega pokrenut krivični postupak za krivična djela učinjena protiv službene dužnosti, protiv polnog integriteta,
seksualnog zlostavljanja i iskorištavanja djeteta, falsifikovanje javne isprave, nedozvoljena proizvodnja i promet
opojnih droga, omogućavanje uživanja opojnih droga, niti lice koje se vodi u Registru …'. -/
def criminalBar : Exception Candidate :=
  { source := lawSrc "čl. 102 st. 4"
    holds := fun c => (c.pending.map Offence.inLawList = some true) ∨ c.convictedBarred = true ∨
      c.inRegister = true }

/-- Law čl. 104 st. 1: 'Poslove nastavnika može da obavlja lice koje, osim opštih uslova utvrđenih opštim propisom o
radu, ispunjava i sljedeće posebne uslove: …'.

Conditions encoded: a vacant teacher's post filled by competition; the general and special conditions met. Exception:
čl. 102 st. 4. Allowed: the school employs him on the post. -/
def lawMayTeach : Norm Candidate Bool :=
  { source := lawSrc "čl. 104 st. 1"
    scope := fun c => c.vacancyByCompetition = true ∧ c.meetsOtherConditions = true
    exceptions := [criminalBar]
    deontic := .permission fun _ employed => employed = true }

/-- Rulebook čl. 5 st. 1 tač. 6: 'увјерење да против њега није покренут кривични поступак за дјела учињена против
достојанства личности, морала, службене дужности, полног интегритета, злостављања дјетета, полног и другог насиља над
дјететом или малољетним лицем.'; with čl. 7 st. 2, čl. 20 st. 1 and law čl. 108 st. 3.

Conditions encoded: a vacant teacher's post filled by competition; proceedings pending for an offence of the list.
Compliant: he is not employed through the competition. -/
def rulebookPending : Norm Candidate Bool :=
  { source := rulebookSrc "čl. 5 st. 1 tač. 6"
    enacted := 20190330
    scope := fun c => c.vacancyByCompetition = true ∧ c.pending.map Offence.inRulebookList = some true
    deontic := .duty fun _ employed => employed = false }

/-- Witness: a technical school advertises a vacant post of physics teacher for a person with work experience. A
candidate who meets the general conditions and holds the degree, the medical certificate and the professional
examination applies; criminal proceedings are pending against him under KZ čl. 187 st. 2 for abusing his own child
(non-sexual). He has no conviction and is not in the register. -/
def witness : Candidate :=
  { vacancyByCompetition := true, meetsOtherConditions := true, pending := some .childAbuse,
    convictedBarred := false, inRegister := false }

theorem law_applies : lawMayTeach.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawMayTeach, List.mem_singleton] at he
  subst he
  simp [criminalBar, witness, Offence.inLawList]

theorem collide : Collide lawMayTeach rulebookPending witness :=
  ⟨law_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: proceedings are pending against a qualified candidate for non-sexual abuse of a child (KZ
čl. 187 st. 2), an offence of the chapter on marriage and family, none of those law čl. 102 st. 4 lists. The law lets
him do a teacher's work (čl. 104 st. 1) and so lets the school employ him; the rulebook makes the absence of
proceedings for 'злостављања дјетета' a condition of applying (čl. 5 st. 1 tač. 6), so he cannot be ranked or
employed. Bylaw against its law, neither yields: no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict lawMayTeach rulebookPending :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: proceedings for an offence on both lists (against sexual integrity) bar him under the law too; nothing
collides. -/
theorem no_collision_both_lists :
    ¬ Collide lawMayTeach rulebookPending { witness with pending := some .sexualIntegrity } :=
  fun ⟨⟨_, h⟩, _⟩ => h criminalBar (by simp [lawMayTeach]) (Or.inl rfl)

/-- Control: proceedings for forgery of a public document, which the law lists and the rulebook omits (doubt 3 of the
candidate): the law bars him and the rulebook does not reach him; nothing collides. -/
theorem no_collision_forgery :
    ¬ Collide lawMayTeach rulebookPending { witness with pending := some .forgeryOfPublicDocument } :=
  fun ⟨_, ⟨⟨_, h⟩, _⟩, _⟩ => by simp [Offence.inRulebookList] at h

/-- Control: no pending proceedings; nothing collides. -/
theorem no_collision_none :
    ¬ Collide lawMayTeach rulebookPending { witness with pending := none } :=
  fun ⟨_, ⟨⟨_, h⟩, _⟩, _⟩ => by simp at h

end BihLaw.Findings.Bih0318
