import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0516, cross-check (MH-568)

Second formalization, written without reading `BihLaw.Findings.Bih0516` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-568, the text in
`corpus/brcko/zakon-o-visokom-obrazovanju-u-brcko-distriktu-bosne-i-hercegovine/` (the official consolidated text
21/24, with 4/26 applied by the project; 4/26 touches none of the articles used here) and, for the history, the
Assembly's prints of 30/09 and 29/18 (skupstinabd.ba, laws register).

**The texts** (Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine, Službeni glasnik Brčko distrikta
BiH 21/24 (prečišćeni tekst), 4/26):

* čl. 161 st. 3: "Rješenje iz člana 29 Zakona o visokom obrazovanju („Službeni glasnik Brčko distrikta BiH“, broj
  30/09) izdato visokoškolskim ustanovama prije stupanja na snagu ovog zakona predstavlja licencu visokoškolske
  ustanove." (29/18 čl. 19 wrote čl. 161, its st. 3 then ending "predstavlja licencu i prvu akreditaciju
  visokoškolske ustanove"; the consolidated text prints the words above. The ending does not matter here.)
* čl. 161 st. 4 names the same act in full: "… prije stupanja na snagu Zakona o visokom obrazovanju u Brčko distriktu
  Bosne i Hercegovine („Službeni glasnik Brčko distrikta BiH“, broj 30/09)". So the law of 30/09 is the Zakon itself,
  in its first publication (the 30/09 print is "ZAKON O VISOKOM OBRAZOVANJU U BRČKO DISTRIKTU BOSNE I HERCEGOVINE",
  adopted on 23 September 2009).
* čl. 29 st. 3 (the decision): "Na osnovu pozitivne ocjene komisije iz stava 1 ovog člana, Odjeljenje donosi rješenje
  o ispunjavanju uslova za osnivanje i početak rada i obavljanje djelatnosti visokog obrazovanja." In 30/09 the same
  decision is čl. 29 st. 4 ("… Odjeljenje donosi rješenje o ispunjavanju uslova …, izdaje dozvolu za rad tj.
  licencu").
* čl. 1: "Zakonom o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (u daljnjem tekstu: Zakon) propisuju se
  …".
* čl. 164: "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine stupio je na snagu 24. oktobra 2009.
  godine, a njegove izmjene i dopune 17. jula 2018. godine, 8. maja 2020. godine i 20. decembra 2022. godine."

**The conditions of st. 3**, joined (a relative participle, "izdato", qualifies the decision; no 'ili'):
(1) a decision "iz člana 29" of the 30/09 law, (2) issued to a higher education institution, (3) "prije stupanja na
snagu ovog zakona". A decision is one *under* čl. 29 of a law only if the Odjeljenje issued it on that basis, and a
law is a basis for decisions only from its entry into force: the 30/09 law's čl. 164 put it in force on the eighth
day after publication, which the consolidated čl. 164 states as 24 October 2009. So (1) carries its date: issued on
24 October 2009 or later (`underArticle29`, encoded with the condition).

**Dates.** "ovog zakona" is the Zakon (čl. 1, and the act st. 3 stands in), in force on 24 October 2009 (čl. 164).
The 30/09 law is the same act, so its entry into force is the same day.

**The defect.** No decision is both issued on or after 24 October 2009 (being one under čl. 29 of the 30/09 law)
and issued before 24 October 2009 (`defect`, from the formal conditions alone: `deadRule_of_formal`).

**Reading.** St. 3 is a paragraph *of the Zakon* (29/18 čl. 19 rewrites čl. 161 of the Zakon), and in the
consolidated text "ovaj zakon" is the Zakon, whose entry into force čl. 164 keeps apart from that of "njegove izmjene
i dopune". Read instead as the entry into force of 29/18 (17 July 2018), the rule is live: a decision under čl. 29
issued in 2010 meets it (`amending_law_reading_live`). The Assembly very likely meant that. The finding rests on
the text as written.
-/

namespace BihLaw.Findings.Bih0516CrossCheck

open BihLaw

/-- The Zakon's entry into force (čl. 164), which is also that of the 30/09 law (the same act). -/
def inForce : Date := ⟨2009, 10, 24⟩

/-- A decision (rješenje). -/
structure Situation where
  /-- the Odjeljenje issued it on the basis of čl. 29 of the Zakon o visokom obrazovanju (30/09) -/
  basisArticle29 : Bool
  /-- "izdato visokoškolskim ustanovama" -/
  toInstitution : Bool
  /-- the day it was issued -/
  issued : Date

/-- What follows from st. 3 (the decision is a licence); the conduct plays no part in a dead rule. -/
abbrev Conduct := Unit

def zvo (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26"
    article }

/-- "Rješenje iz člana 29 Zakona o visokom obrazovanju (… 30/09)": issued on that basis, hence on a day the 30/09
law was in force. -/
def underArticle29 (s : Situation) : Prop :=
  s.basisArticle29 = true ∧ inForce ≤ s.issued

/-- čl. 161 st. 3, with "ovog zakona" in force on `t`. A rule that something counts as a licence: written as a
permission (the institution may rely on it as its licence); the conditions are what matters. -/
def ruleBefore (t : Date) : Norm Situation Conduct :=
  { source := zvo "čl. 161 st. 3"
    enacted := 20180717
    scope := fun s => underArticle29 s ∧ s.toInstitution = true ∧ s.issued < t
    deontic := .permission fun _ _ => True }

/-- čl. 161 st. 3 as written: "prije stupanja na snagu ovog zakona", 24 October 2009. -/
def rule : Norm Situation Conduct := ruleBefore inForce

/-- čl. 161 st. 3 as written is a dead rule: a decision under čl. 29 of the 30/09 law is issued on 24 October 2009
or later, so none is issued before 24 October 2009. -/
theorem defect : DeadRule rule :=
  deadRule_of_formal (P := fun s => inForce ≤ s.issued ∧ s.issued < inForce)
    (fun _ ⟨⟨_, h1⟩, _, h2⟩ => ⟨h1, h2⟩)
    (fun _ ⟨h1, h2⟩ => by rw [Date.le_def] at h1; rw [Date.lt_def] at h2; omega)

/-- The reading not taken: before 29/18's entry into force (17 July 2018). A decision under čl. 29 issued to an
institution on 1 March 2010 meets the conditions. -/
theorem amending_law_reading_live : ¬ DeadRule (ruleBefore ⟨2018, 7, 17⟩) :=
  not_deadRule_of_scope (s := { basisArticle29 := true, toInstitution := true, issued := ⟨2010, 3, 1⟩ })
    ⟨⟨rfl, by decide⟩, rfl, by decide⟩

end BihLaw.Findings.Bih0516CrossCheck
