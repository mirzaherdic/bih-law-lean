import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1829: national composition of the federal police officers: by the 1991 census (Zakon o policijskim službenicima Federacije Bosne i Hercegovine čl. 4) vs the composition of all employees of the Federal Ministry of Internal Affairs and the Police Administration by the last census (Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine čl. 11)

Formalized in MH-1342, on the readings of BIH-0391 (Unsko-sanski kanton).

Zakon o policijskim službenicima Federacije Bosne i Hercegovine (ZPS; Službene novine Federacije BiH 27/05, 70/08, 44/11,
13/18, amendments applied in `corpus/`), čl. 4 (27/05, not amended; in force 5. 5. 2005): 'Struktura policijskih
službenika u policijskom organu odražava nacionalnu strukturu stanovništva FBiH prema popisu stanovništva iz 1991.
godine.' čl. 2 st. 1: 'Ovaj Zakon primjenjuje se na policijske službenike zaposlene u Federalnoj upravi policije (u
daljnjem tekstu: policijski organ).'

Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine (ZUP; Službene novine Federacije BiH 81/14, not amended;
published 3. 10. 2014, in force on the eighth day, čl. 103: 11. 10. 2014), čl. 11: 'Struktura uposlenika Federalnog
ministarstva i Uprave policije odražava nacionalnu strukturu stanovništva prema posljednjem važećem popisu stanovništva
u Bosni i Hercegovini.' čl. 36: 'Policijski službenici koji su uposlenici Uprave policije …': police officers are among
the 'uposlenici' čl. 11 counts.

Modelling choices.
* Situation: one constituent people (or the Others); the number of police officers of the Police Administration; the
  number of the other employees čl. 11 counts with them; the people's share in the population čl. 4 names by the 1991
  census and in the population čl. 11 names by the last census (per mille). The two readings of 'uposlenika Federalnog
  ministarstva i Uprave policije' (all of them together, or those of each body) differ only in which other employees are
  counted, so `others` covers both. Whether čl. 11, which says only 'stanovništva', means the Federation or the whole
  country changes only the figure `shareLast`.
* Conduct: the number of members of that people among the police officers and among the other employees counted.
* 'odražava nacionalnu strukturu stanovništva' (the same words in both) is read as: the composition matches the census
  shares.
* 'posljednjem važećem popisu' is read as the last census held. Read as the census the Constitution declares applicable
  (1991), both articles would use one census; the words name the last one.
* Headcounts and census figures are facts and are not in corpus/. `conflict_of_gap` proves the conflict wherever the
  people's 1991 quota among the police officers alone exceeds its last-census quota among all employees counted; the
  witness uses illustrative figures; `no_collision_many_others` shows that the condition matters.

Priority.
* One legal order, one rank, two acts. *Lex specialis* points to ZPS čl. 4 (police officers, a part of the employees),
  *lex posterior* to ZUP čl. 11 (2014 against 2005): not settled (`unsettled_specialis_posterior`).
* ZUP čl. 85 st. 2: 'Policijski službenici Uprave policije ostvaruju prava, dužnosti i odgovornosti iz radnih odnosa u
  skladu sa Zakonom o policijskim službenicima.' It is not encoded as a yielding clause: it speaks of the officers' own
  rights, duties and liabilities, and the national composition of the staff is none of these but a rule for the two
  bodies. St. 1 keeps this law's own rules for the civil servants and employees ('osim u pitanjima koja su ovim zakonom
  drukčije uređena') and st. 2 has no such words, so a reader may take st. 2 to hand the officers over whole:
  čl. 11 would then be left with the other employees and nothing would collide (`no_collision_if_85_takes_officers_out`).
  That is the finding's main doubt; čl. 11 itself names the employees of the Police Administration without excepting
  its officers.
* The Constitution of the Federation (čl. IX.11a, IX.7: the 1991 census until Annex 7 is fully implemented) sides with
  ZPS čl. 4 (BIH-1830); superior rank does not order the two laws.
-/

namespace BihLaw.Findings.Bih1829

/-- The staff of the Federal Ministry of Internal Affairs and the Police Administration, for one people. -/
structure Staffing where
  /-- Police officers of the Federal Police Administration (ZPS čl. 2 st. 1). -/
  police : Nat
  /-- The other employees ZUP čl. 11 counts together with the police officers. -/
  others : Nat
  /-- The people's share of the population of the Federation in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share of the population in the last census in Bosnia and Herzegovina, per mille. -/
  shareLast : Nat
  deriving Repr

/-- Members of the people among the police officers and among the other employees counted. -/
structure Members where
  amongPolice : Nat
  amongOthers : Nat
  deriving Repr

def zpsSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o policijskim službenicima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 27/05, 70/08, 44/11, 13/18",
    article := "čl. 4" }

def zupSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 81/14",
    article := "čl. 11" }

/-- ZPS čl. 4: 'Struktura policijskih službenika u policijskom organu odražava nacionalnu strukturu stanovništva FBiH
prema popisu stanovništva iz 1991. godine.'

Conditions encoded: there are police officers in the police body. Compliant: the people's share among them is its 1991
share. In force 5. 5. 2005. -/
def zps : Norm Staffing Members :=
  { source := zpsSource
    enacted := 20050505
    scope := fun s => 0 < s.police
    deontic := .duty fun s m => m.amongPolice * 1000 = s.share1991 * s.police }

/-- ZUP čl. 11: 'Struktura uposlenika Federalnog ministarstva i Uprave policije odražava nacionalnu strukturu
stanovništva prema posljednjem važećem popisu stanovništva u Bosni i Hercegovini.'

Conditions encoded: there are employees (police officers or others). Compliant: the people's share among all of them is
its share in the last census. In force 11. 10. 2014. -/
def zup : Norm Staffing Members :=
  { source := zupSource
    enacted := 20141011
    scope := fun s => 0 < s.police + s.others
    deontic := .duty fun s m =>
      (m.amongPolice + m.amongOthers) * 1000 = s.shareLast * (s.police + s.others) }

/-- ZPS čl. 4 is the more special: every situation with police officers has employees, not the other way round. -/
theorem zps_moreSpecific : PrevailsBy .specialis zps zup :=
  ⟨rfl, rfl, fun s (h : 0 < s.police) => (show 0 < s.police + s.others by omega),
    ⟨{ police := 0, others := 1, share1991 := 0, shareLast := 0 }, (by decide : 0 < 0 + 1),
      fun h => Nat.lt_irrefl 0 h⟩⟩

theorem acts_ne : zup.source.act ≠ zps.source.act := by
  show "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine" ≠
    "Zakon o policijskim službenicima Federacije Bosne i Hercegovine"
  decide

/-- ZUP čl. 11 is the later. -/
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
people with 300 per mille of the population in the 1991 census and 50 per mille in the last one. -/
def witness : Staffing := { police := 1000, others := 200, share1991 := 300, shareLast := 50 }

/-- The witness in words: ZPS čl. 4 asks for 300 members of the people among the 1.000 police officers, ZUP čl. 11 for 60
among all 1.200 employees, the police officers included. No staffing has both. -/
theorem conflict : GenuineConflict zps zup :=
  ⟨witness, conflict_of_gap witness (by decide) (by decide)⟩

/-- Control: with enough other employees the two can be met together (300 among the police officers, none among 5.000
others: 300 of 6.000 is 50 per mille). -/
theorem no_collision_many_others :
    ¬ Collide zps zup { police := 1000, others := 5000, share1991 := 300, shareLast := 50 } := by
  intro ⟨_, _, h⟩
  exact h { amongPolice := 300, amongOthers := 0 } ⟨rfl, rfl⟩

/-- Control: a people with the same share in both censuses: the norms meet. -/
theorem no_collision_equal_shares :
    ¬ Collide zps zup { police := 1000, others := 200, share1991 := 50, shareLast := 50 } := by
  intro ⟨_, _, h⟩
  exact h { amongPolice := 50, amongOthers := 10 } ⟨rfl, rfl⟩

/-- ZUP čl. 11 with čl. 85 st. 2 read as handing the composition of the police officers over to the ZPS, so that čl. 11
is left with the other employees. Not the reading taken (module header). -/
def zupWithoutOfficers : Norm Staffing Members :=
  { zup with
    scope := fun s => 0 < s.others
    deontic := .duty fun s m => m.amongOthers * 1000 = s.shareLast * s.others }

/-- The doubt, made exact: on that reading the two articles speak of different employees and the witness meets both (300
members among the 1.000 police officers, 10 among the 200 others). -/
theorem no_collision_if_85_takes_officers_out : ¬ Collide zps zupWithoutOfficers witness := by
  intro ⟨_, _, h⟩
  exact h { amongPolice := 300, amongOthers := 10 } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1829
