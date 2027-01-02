import BihLaw.Findings.Bih3999

/-!
# BIH-4003: a weapon owner in Zeničko-dobojski kanton convicted of an offence, also with a fine or a suspended sentence, loses the weapon papers and the approval and is refused a new one (Zakon o nabavljanju, držanju i nošenju oružja i municije čl. 8 st. 2 tač. c, čl. 23 st. 1, čl. 10 st. 2, čl. 37 st. 1) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3529, with the shared model of BIH-3999 (`BihLaw/Findings/Bih3999.lean`: the situation type, the federal norms with their quotes, the answers
to the common questions, the readings not taken). This module adds the cantonal law.

**The cantonal law.** Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18.
* čl. 8 st. 2 tač. c: 'da lice nije osuđivano za krivično djelo, odnosno da se protiv lica ne vodi istraga ili krivični postupak, osim za krivična djela protiv
  bezbjednosti javnog saobraćaja'.
* čl. 10 st. 2: 'Ukoliko fizičko lice ne ispunjava jedan od uslova za nabavljanje oružja propisanih ovim zakonom, nadležna policijska stanica odbit će zahtjev'.
* čl. 23 st. 1: 'Odobrenje za nabavljanje oružja ili municije oduzet će se ako poslije izdavanja odobrenja nastupi neki od razloga iz člana 8. stav (2) tačke b),
  c), …'.
* čl. 37 st. 1: 'Oružje i municija, kao i oružni list, odnosno odobrenje za držanje oružja, oduzet će se uz rješenje ako nastupi neki od razloga iz člana 8. stav
  (2) tačke b), c), …'.
* čl. 1 st. 2: the law does not cover the named services 'kada drže i nose oružje i municiju po propisima svoje službe'.

Every traffic offence is left out. 'Razlozi iz člana 8.' are worded there as conditions: the ground is that the condition is not met. This act joins the two conditions
with 'odnosno', here 'and, respectively': neither a conviction nor proceedings. Were it read as 'or', `Bih3999.literal_or_does_not_reach` would hold here too.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4003

open BihLaw Bih1792 Bih3999

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18", article }

/-- čl. 37 st. 1 with čl. 8 st. 2 tač. c. Conditions: the owner has the papers; convicted since, not of a traffic offence. -/
def papersTaken : Norm Person Measure := loss (zdk "čl. 37 st. 1") (zdk "čl. 1 st. 2") .weaponPapers (NotMet AnyTraffic)

/-- čl. 23 st. 1 with čl. 8 st. 2 tač. c. The same for an approval not yet used. -/
def approvalTaken : Norm Person Measure := loss (zdk "čl. 23 st. 1") (zdk "čl. 1 st. 2") .approval (NotMet AnyTraffic)

/-- čl. 10 st. 2 with čl. 8 st. 2 tač. c. Conditions: an application; convicted, as above. -/
def applicationRefused : Norm Person Decision := refusal (zdk "čl. 10 st. 2") (zdk "čl. 1 st. 2") (NotMet AnyTraffic)

/-- The witness in words: the adult owner of a hunting weapon with valid papers is fined for theft by a judgment that has just become final; no proceedings run
and nothing else speaks against them. čl. 37 st. 1 orders the police to take the papers because čl. 8 st. 2 tač. c is no longer met; KZ čl. 117 st. 2 with
čl. 118 st. 1 tač. c lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict noLoss papersTaken :=
  owner_conflict "Zeničko-dobojski" rfl (by simp [AnyTraffic]) .weaponPapers .fine trivial (by decide)

/-- The same owner with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict noLoss papersTaken :=
  owner_conflict "Zeničko-dobojski" rfl (by simp [AnyTraffic]) .weaponPapers .suspended trivial (by decide)

/-- A person fined for theft who holds an approval not yet used. -/
theorem conflict_approval : GenuineConflict noLoss approvalTaken :=
  owner_conflict "Zeničko-dobojski" rfl (by simp [AnyTraffic]) .approval .fine trivial (by decide)

/-- A person who paid a fine a year ago applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onPerson noConsequence) applicationRefused :=
  refusal_after_fine "Zeničko-dobojski" rfl (by simp [AnyTraffic]) (fun _ h => nomatch h)

/-- A person who served six years for robbery eleven years ago applies for an approval; whether or not the bar is a legal consequence. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onPerson (rehabilitationUnder ⟨isConsequence, true⟩)) applicationRefused :=
  refusal_after_prison isConsequence "Zeničko-dobojski" rfl (by simp [AnyTraffic]) (fun _ h => nomatch h)

end BihLaw.Findings.Bih4003
