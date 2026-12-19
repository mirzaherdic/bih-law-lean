import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0391: national composition of USK police officers: by the 1991 census (Zakon o policijskim službenicima Unsko-sanskog kantona čl. 4) vs the composition of all employees of the Ministry and the Police Administration by the last census (Zakon o unutrašnjim poslovima Unsko-sanskog kantona čl. 5)

Formalized in MH-651. Compare BIH-0390 (the same ZUP čl. 5 against the Constitution of the Federation).

Zakon o policijskim službenicima Unsko-sanskog kantona (ZPS; Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni
tekst; the act 14/06 in force on 13. 9. 2006), čl. 4: 'Struktura policijskih službenika u policijskom organu odražava
nacionalni sastav stanovništva na teritoriji koju obuhvata Kanton prema popisu iz 1991. godine.' čl. 2 st. 1: 'Ovaj
Zakon primjenjuje se na policijske službenike zaposlene u Upravi policije Ministarstva unutrašnjih poslova Kantona (u
daljem tekstu i za potrebe ovog Zakona: policijski organ).' čl. 4 is not changed by 31/18 or 8/24; the amending laws
5/08 and 3/14 (not read) are older than the ZUP either way.

Zakon o unutrašnjim poslovima Unsko-sanskog kantona (ZUP; Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24;
13/16 in force on 9. 9. 2016; čl. 5 and 73 not amended), čl. 5: 'Sastav zaposlenih u Ministarstvu i Upravi policije
odražava nacionalnu strukturu stanovništva na teritoriji koju obuhvata Kanton, prema posljednjem popisu stanovništva u
Bosni i Hercegovini.' čl. 73 st. 1: 'Poslove i zadatke iz nadležnosti Ministarstva i Uprave policije vrše državni
službenici, policijski službenici i namještenici.' st. 2: 'Policijski službenici su zaposlenici Uprave policije …'.

Modelling choices.
* Situation: one constituent people (or the Others); the number of police officers of the police body; the number of
  the other employees ZUP čl. 5 counts together with them; the people's share of the population of the canton's
  territory in the 1991 census and in the last census (per mille). The two readings of 'zaposlenih u Ministarstvu i
  Upravi policije' (all employees of both together, or the employees of each, here the Police Administration) differ
  only in which other employees are counted, so both are covered by `others`.
* Conduct: the number of members of that people among the police officers and among the other employees counted.
* 'odražava nacionalni sastav / nacionalnu strukturu stanovništva' is read alike in both articles (and as in
  BIH-0390): the composition matches the census shares.
* The headcounts and census figures are facts, not legal texts, and are not in corpus/. `conflict_of_gap` proves the
  conflict in every situation where the people's 1991 quota among the police officers alone exceeds its last-census
  quota among all the employees counted: there the other employees are too few to bring the total down to the last
  census. The witness uses illustrative figures; `no_collision_many_others` shows the condition matters.
* No express clause decides. ZUP čl. 73 st. 2 sentence 2 ('Radno pravni status policijskih službenika uređen je
  Zakonom o policijskim službenicima …') is not read as taking the composition out of čl. 5: st. 3 says the same of the
  civil servants and namještenici ('čiji je radno pravni status uređen propisom o državnoj službi'), and st. 1 names
  only these three categories, so if the composition of the workforce were part of 'radno pravni status', st. 2 and 3
  would hand every employee's composition to other laws and leave čl. 5 of the same act no case. Neither article says
  'ako … nije drugačije određeno'.
* Priority: one legal order, one rank, two acts. *Lex specialis* points to ZPS čl. 4 (police officers only, part of
  the employees ZUP čl. 5 counts: its scope here needs police officers, the ZUP's any employees); *lex posterior* to
  ZUP čl. 5 (2016 against 2006). An earlier special rule against a later general one is not settled
  (`unsettled_specialis_posterior`). The Constitution of the Federation (čl. V.1 tač. c, IX.11a: proportional
  representation in the cantonal ministries by the 1991 census until Annex 7 is fully implemented) sides with ZPS
  čl. 4 (BIH-0390); superior rank does not order the two cantonal laws.
-/

namespace BihLaw.Findings.Bih0391

/-- The staff of the USK Ministry of Internal Affairs and its Police Administration, for one people. -/
structure Staffing where
  /-- Police officers of the police body (ZPS čl. 2 st. 1). -/
  police : Nat
  /-- The other employees ZUP čl. 5 counts together with the police officers (civil servants and namještenici). -/
  others : Nat
  /-- The people's share of the canton's population in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census in Bosnia and Herzegovina, per mille. -/
  shareLast : Nat
  deriving Repr

/-- Members of the people among the police officers and among the other employees counted. -/
structure Members where
  amongPolice : Nat
  amongOthers : Nat
  deriving Repr

def zpsSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst",
    article := "čl. 4" }

def zupSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24",
    article := "čl. 5" }

/-- ZPS čl. 4: 'Struktura policijskih službenika u policijskom organu odražava nacionalni sastav stanovništva na
teritoriji koju obuhvata Kanton prema popisu iz 1991. godine.'

Conditions encoded: there are police officers in the police body. Compliant: the people's share among them is its
1991 share. Enacted: 14/06, in force 13. 9. 2006. -/
def zps : Norm Staffing Members :=
  { source := zpsSource
    enacted := 20060913
    scope := fun s => 0 < s.police
    deontic := .duty fun s m => m.amongPolice * 1000 = s.share1991 * s.police }

/-- ZUP čl. 5: 'Sastav zaposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva na
teritoriji koju obuhvata Kanton, prema posljednjem popisu stanovništva u Bosni i Hercegovini.'

Conditions encoded: there are employees (police officers or others). Compliant: the people's share among all of them
is its share in the last census. Enacted: 13/16, in force 9. 9. 2016. -/
def zup : Norm Staffing Members :=
  { source := zupSource
    enacted := 20160909
    scope := fun s => 0 < s.police + s.others
    deontic := .duty fun s m =>
      (m.amongPolice + m.amongOthers) * 1000 = s.shareLast * (s.police + s.others) }

/-- ZPS čl. 4 is the more special: every situation with police officers has employees, not the other way round. -/
theorem zps_moreSpecific : PrevailsBy .specialis zps zup :=
  ⟨rfl, rfl, fun s (h : 0 < s.police) => (show 0 < s.police + s.others by omega),
    ⟨{ police := 0, others := 1, share1991 := 0, shareLast := 0 }, (by decide : 0 < 0 + 1),
      fun h => Nat.lt_irrefl 0 h⟩⟩

theorem acts_ne : zup.source.act ≠ zps.source.act := by
  show "Zakon o unutrašnjim poslovima Unsko-sanskog kantona" ≠ "Zakon o policijskim službenicima Unsko-sanskog kantona"
  decide

/-- ZUP čl. 5 is the later. -/
theorem zup_later : PrevailsBy .posterior zup zps :=
  ⟨rfl, rfl, acts_ne, by decide, by decide⟩

/-- Wherever the people's 1991 quota among the police officers exceeds its last-census quota among all the employees
counted, the norms collide genuinely: the members among the police officers alone already exceed what the last census
allows for all, and the earlier special and the later general law are not settled. -/
theorem conflict_of_gap (s : Staffing) (hp : 0 < s.police)
    (hgap : s.shareLast * (s.police + s.others) < s.share1991 * s.police) :
    GenuineConflictAt zps zup s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hp,
      Norm.applies_of_no_exceptions rfl (show 0 < s.police + s.others by omega),
      fun m ⟨h1, h2⟩ => by
        have h1' : m.amongPolice * 1000 = s.share1991 * s.police := h1
        have h2' : (m.amongPolice + m.amongOthers) * 1000 = s.shareLast * (s.police + s.others) := h2
        generalize s.share1991 * s.police = A at h1' hgap
        generalize s.shareLast * (s.police + s.others) = B at h2' hgap
        omega⟩,
    unsettled_specialis_posterior zps_moreSpecific zup_later⟩

/-- Witness (illustrative figures, not census or headcount data): 1.000 police officers and 200 other employees; a
people with 300 per mille of the canton's population in the 1991 census and 50 per mille in the last one. ZPS čl. 4
asks for 300 of its members among the police officers, ZUP čl. 5 for 60 among all 1.200 employees. -/
def witness : Staffing := { police := 1000, others := 200, share1991 := 300, shareLast := 50 }

/-- The conflict in the witness. -/
theorem conflict : GenuineConflict zps zup :=
  ⟨witness, conflict_of_gap witness (by decide) (by decide)⟩

/-- Control: with enough other employees the two can be met together (300 among the police officers, none among
5.000 others: 300 of 6.000 is 50 per mille). -/
theorem no_collision_many_others :
    ¬ Collide zps zup { police := 1000, others := 5000, share1991 := 300, shareLast := 50 } := by
  intro ⟨_, _, h⟩
  exact h { amongPolice := 300, amongOthers := 0 } ⟨rfl, rfl⟩

/-- Control: a people with the same share in both censuses: the norms meet. -/
theorem no_collision_equal_shares :
    ¬ Collide zps zup { police := 1000, others := 200, share1991 := 50, shareLast := 50 } := by
  intro ⟨_, _, h⟩
  exact h { amongPolice := 50, amongOthers := 10 } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0391
