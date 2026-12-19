import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0391, cross-check (MH-666)

Second, independent formalization of BIH-0391 (`docs/method/cross-check.md`), written from the claim in MH-666 and
the articles in `corpus/canton-unsko-sanski/zakon-o-policijskim-sluzbenicima-unsko-sanskog-kantona/` (Službeni
glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst) and
`corpus/canton-unsko-sanski/zakon-o-unutrasnjim-poslovima-unsko-sanskog-kantona/` (Službeni glasnik Unsko-sanskog
kantona 13/16, 16/17, 8/24, amendments applied in the corpus text), before the first module was opened.

**The texts.**

* Zakon o policijskim službenicima (ZPS) čl. 4: "Struktura policijskih službenika u policijskom organu odražava
  nacionalni sastav stanovništva na teritoriji koju obuhvata Kanton prema popisu iz 1991. godine." čl. 2 st. 1:
  "Ovaj Zakon primjenjuje se na policijske službenike zaposlene u Upravi policije Ministarstva unutrašnjih poslova
  Kantona (u daljem tekstu i za potrebe ovog Zakona: policijski organ)." čl. 1: the act regulates "policijske
  ovlasti i radno-pravni status policijskih službenika".
* Zakon o unutrašnjim poslovima (ZUP) čl. 5: "Sastav zaposlenih u Ministarstvu i Upravi policije odražava
  nacionalnu strukturu stanovništva na teritoriji koju obuhvata Kanton, prema posljednjem popisu stanovništva u
  Bosni i Hercegovini." čl. 3 st. 1: "Uprava policije je kantonalna uprava u sastavu Ministarstva". čl. 73 st. 1:
  "Poslove i zadatke iz nadležnosti Ministarstva i Uprave policije vrše državni službenici, policijski službenici i
  namještenici." St. 2: "Policijski službenici su zaposlenici Uprave policije … Radno pravni status policijskih
  službenika uređen je Zakonom o policijskim službenicima Unsko-sanskog kantona." St. 4: the posts are set by the
  rulebook on internal organisation.

**The model.** The situation is the staffing of the USK Ministry of Internal Affairs with its Police
Administration: the number of police officers' posts and of the other employees' posts (civil servants and
employees, čl. 73 st. 1, 3), as the rulebook sets them (čl. 73 st. 4), and the shares (per cent) of the constituent
peoples and the Others in the canton's population by the 1991 census and by the last census. The conduct is the
staffing: how many members of each group fill the police officers' posts and the other posts. A conduct that does
not fill the posts is no staffing of the situation (`Fills`, in both compliance conditions).

* *ZPS čl. 4* (`police`): where the police organ has police officers, their shares are the 1991 census shares.
* *ZUP čl. 5* (`ministry`): the shares of all employees of the Ministry and the Police Administration together
  (police officers included, čl. 73 st. 2) are the last census shares.

The general result (`no_staffing_of_excess`): for any group whose share of the police officers' posts by the 1991
census exceeds its share of all posts by the last census, no staffing meets both. That is the claim's "the other
employees are too few to offset the police officers' 1991 shares".

**Readings.**

* 'odražava' is read in both articles as shares equal to the census shares. A tolerance the same in both would
  leave the collision wherever the excess of `no_staffing_of_excess` is larger than it.
* ZUP čl. 5 "Sastav zaposlenih u Ministarstvu i Upravi policije" is read as the composition of all employees of the
  two together (the claim's reading; the Police Administration is part of the Ministry, čl. 3 st. 1). Read as each
  body separately, the Police Administration's own staff (police officers and its civil servants and employees)
  would have to reflect the last census, and the same collision arises with the Police Administration's other
  employees as the offsetting group.
* "posljednji popis" is the last census whose results are published. The collision needs it to differ from 1991;
  the census results are not in `corpus/`, so the witness's shares are hypothetical and that fact is not checked
  here.
* ZUP čl. 73 st. 2 ("Radno pravni status policijskih službenika uređen je Zakonom o policijskim službenicima") is
  not read as a clause by which čl. 5 yields: the national composition of the whole staff is not the labour-law
  status of a police officer, and čl. 5 itself names the Police Administration's employees. Read as a yield, it
  would add an `express` basis for ZPS, which `specialis` gives already; the conflict stays genuine as long as
  `posterior` points to the ZUP (below).

**Priority.** Two laws of the same canton and rank, different acts. ZPS čl. 4 governs only where there are police
officers in the police organ, a strictly narrower class than all employees of the Ministry and the Police
Administration: `specialis` points to the ZPS. The ZUP entered into force on 9 September 2016 (published 1 September
2016, Službeni glasnik USK 13/16, the masthead recorded in its `meta.json`; čl. 101: "osmog dana od dana
objavljivanja"); the ZPS before 1 January 2007 (its čl. 126 st. 5: an appointment "nakon stupanja na snagu ovog
Zakona, a prije 1. 1. 2007. godine"; the original 14/06 is not in `corpus/`, so the exact day is a parameter `e`):
`posterior` points to the ZUP. Rules pointing opposite ways leave the conflict genuine
(`unsettled_specialis_posterior`). The ZPS is a consolidated text with amending laws 5/08, 3/14, 31/18 and 8/24;
were čl. 4 dated after 9 September 2016, the ZPS would be both special and later and the collision settled
(`settled_of_later`): the conflict rests on the act dates, as `Norm.enacted` takes them.
-/

namespace BihLaw.Findings.Bih0391CrossCheck

open BihLaw

/-- The constituent peoples and the Others. -/
inductive Group where
  | bosniaci | srbi | hrvati | ostali
  deriving DecidableEq, Repr

/-- The sum over the four groups. -/
def total (f : Group → Nat) : Nat := f .bosniaci + f .srbi + f .hrvati + f .ostali

/-- The staffing of the USK Ministry of Internal Affairs and its Police Administration. -/
structure Situation where
  /-- the Ministry of Internal Affairs of Unsko-sanski kanton with its Police Administration (ZUP čl. 1, 3) -/
  uskMinistry : Bool
  /-- posts of police officers employed in the Police Administration (ZPS čl. 2 st. 1; ZUP čl. 73 st. 2) -/
  policePosts : Nat
  /-- posts of the other employees: civil servants and employees (ZUP čl. 73 st. 1, 3) -/
  otherPosts : Nat
  /-- each group's share of the canton's population by the 1991 census, per cent -/
  share1991 : Group → Nat
  /-- each group's share of the canton's population by the last census, per cent -/
  shareLast : Group → Nat

/-- The staffing: members of each group in the police officers' posts and in the other posts. -/
structure Conduct where
  police : Group → Nat
  others : Group → Nat

/-- The conduct fills the posts the situation has. -/
def Fills (s : Situation) (c : Conduct) : Prop :=
  total c.police = s.policePosts ∧ total c.others = s.otherPosts

/-- ZPS čl. 4 met: the police officers' shares are the 1991 shares. -/
def PoliceCompliant (s : Situation) (c : Conduct) : Prop :=
  Fills s c ∧ ∀ g, c.police g * 100 = s.share1991 g * s.policePosts

/-- ZUP čl. 5 met: all employees' shares are the last census shares. -/
def MinistryCompliant (s : Situation) (c : Conduct) : Prop :=
  Fills s c ∧ ∀ g, (c.police g + c.others g) * 100 = s.shareLast g * (s.policePosts + s.otherPosts)

def zps : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
    article := "čl. 4; čl. 2 st. 1" }

def zup : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24"
    article := "čl. 5; čl. 73 st. 2" }

/-- ZPS čl. 4: "Struktura policijskih službenika u policijskom organu odražava nacionalni sastav stanovništva na
teritoriji koju obuhvata Kanton prema popisu iz 1991. godine." Conditions: police officers employed in the Police
Administration of the USK Ministry (čl. 2 st. 1), so a police organ with police officers. No exception is written.
`e`: the day the act entered into force (before 1 January 2007, čl. 126 st. 5). -/
def police (e : Nat) : Norm Situation Conduct :=
  { source := zps
    enacted := e
    scope := fun s => s.uskMinistry = true ∧ 0 < s.policePosts
    deontic := .duty PoliceCompliant }

/-- ZUP čl. 5: "Sastav zaposlenih u Ministarstvu i Upravi policije odražava nacionalnu strukturu stanovništva na
teritoriji koju obuhvata Kanton, prema posljednjem popisu stanovništva u Bosni i Hercegovini." Conditions: the
employees of the USK Ministry and its Police Administration, police officers among them (čl. 73 st. 1, 2). No
exception is written. In force on 9 September 2016 (čl. 101; published 1 September 2016). -/
def ministry : Norm Situation Conduct :=
  { source := zup
    enacted := 20160909
    scope := fun s => s.uskMinistry = true
    deontic := .duty MinistryCompliant }

/-- The general collision: a group whose 1991 share of the police officers' posts is more than its last-census
share of all posts. -/
theorem no_staffing_of_excess (s : Situation) (g : Group)
    (hx : s.shareLast g * (s.policePosts + s.otherPosts) < s.share1991 g * s.policePosts) (c : Conduct) :
    ¬ (PoliceCompliant s c ∧ MinistryCompliant s c) := by
  intro ⟨⟨_, hp⟩, ⟨_, hm⟩⟩
  have h1 := hp g
  have h2 := hm g
  have hle : c.police g * 100 ≤ (c.police g + c.others g) * 100 :=
    Nat.mul_le_mul_right _ (Nat.le_add_right _ _)
  rw [h1, h2] at hle
  exact absurd hle (Nat.not_le_of_gt hx)

/-- A hypothetical staffing: 180 police officers' posts and 20 other posts; the Serbs 20 % of the population by
1991 and 10 % by the last census (the Bosniaks 70 % and 80 %, the Croats and the Others 5 % in both). -/
def witness : Situation :=
  { uskMinistry := true, policePosts := 180, otherPosts := 20
    share1991 := fun | .bosniaci => 70 | .srbi => 20 | .hrvati => 5 | .ostali => 5
    shareLast := fun | .bosniaci => 80 | .srbi => 10 | .hrvati => 5 | .ostali => 5 }

/-- Each article alone can be met in the witness: the clash is not an artefact of whole numbers. -/
theorem police_satisfiable : ∃ c, PoliceCompliant witness c :=
  ⟨⟨fun | .bosniaci => 126 | .srbi => 36 | .hrvati => 9 | .ostali => 9,
     fun | .bosniaci => 20 | _ => 0⟩,
   ⟨rfl, rfl⟩, fun g => by cases g <;> rfl⟩

theorem ministry_satisfiable : ∃ c, MinistryCompliant witness c :=
  ⟨⟨fun | .bosniaci => 150 | .srbi => 20 | .hrvati => 5 | .ostali => 5,
     fun | .bosniaci => 10 | .srbi => 0 | .hrvati => 5 | .ostali => 5⟩,
   ⟨rfl, rfl⟩, fun g => by cases g <;> rfl⟩

/-- In the witness — the USK Ministry with 180 police officers and 20 other employees, the Serbs 20 % of the
population by 1991 and 10 % by the last census — ZPS čl. 4 needs 36 Serb police officers (20 % of 180) and ZUP
čl. 5 at most 20 Serb employees in all (10 % of 200). Both articles govern it (a police organ with police officers;
the employees of the Ministry and its Police Administration). No staffing meets both. ZPS čl. 4 is special
(police officers only), ZUP čl. 5 later (2016 against an act in force before 2007): the rules point opposite ways,
and no clause says which prevails, so the conflict is genuine. -/
theorem conflict (e : Nat) (he0 : 0 < e) (he : e < 20070101) :
    GenuineConflict (police e) ministry := by
  refine ⟨witness, ⟨⟨⟨rfl, by decide⟩, by intro x hx; cases hx⟩, ⟨rfl, by intro x hx; cases hx⟩, ?_⟩, ?_⟩
  · intro c
    exact no_staffing_of_excess witness .srbi (by decide) c
  · have hspec : PrevailsBy .specialis (police e) ministry := by
      refine ⟨rfl, rfl, fun t ht => ht.1, ?_⟩
      exact ⟨{ witness with policePosts := 0 }, rfl, fun h => Nat.lt_irrefl 0 h.2⟩
    have hpost : PrevailsBy .posterior ministry (police e) := by
      refine ⟨rfl, rfl, ⟨?_, he0, ?_⟩⟩
      · simp [ministry, police, zup, zps]
      · show e < 20160909
        omega
    exact unsettled_specialis_posterior hspec hpost

/-- Were ZPS čl. 4 dated after the ZUP, the ZPS would be both special and later: the collision settled for it. -/
theorem settled_of_later (e : Nat) (he : 20160909 < e) : Settled (police e) ministry := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, fun t ht => ht.1,
    ⟨{ witness with policePosts := 0 }, rfl, fun h => Nat.lt_irrefl 0 h.2⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    obtain ⟨t, ht, hn⟩ := hp.2.2.2
    exact hn ht.1
  | posterior =>
    have h : e < 20160909 := hp.2.2.2.2
    omega
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih0391CrossCheck
