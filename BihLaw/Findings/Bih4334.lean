import BihLaw.Defeasible

/-!
# BIH-4334 (rejected): priority in employment for the close family of a survivor of wartime sexual violence, Zeničko-dobojski kanton

* FBiH, Zakon o zaštiti civilnih žrtava rata (ZCZ; 60/23), čl. 11 st. 1 j): 'prioritetno zapošljavanje'. St. 3: the rights of f) to m) 'regulišu se propisima kantona i finansiraju iz kantonalnih
  budžeta'. St. 4: 'Prava iz stava (1) tačke f), h), i), j), k) i l) ostvaruju i članovi uže porodice posebne kategorije civilnih žrtava rata.'
* Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti … (ZDK; 4/25), čl. 87 st. 1 h): 'prioritetno zapošljavanje'. St. 2: 'Prava iz stava (1) tačka a), f), g), i), j) i k) ovog člana ostvaruju
  i članovi uže porodice civilnih žrtava rata.' Čl. 86: 'Uslovi, način i postupak ostvarivanja prava priznatih po osnovu statusa civilnih žrtava rata kao i članova njihovih porodica provodit
  će se po odredbama Federalnog zakona i odredbama ovog Zakona.'

**Why nothing collides.** ZDK čl. 87 st. 2 gives rights to the close family of every civilian victim and has no 'samo': it gives item h) to none of them and refuses it to none. And čl. 86 has the
rights of victims and of their families carried out under the federal law too; the amending law 8/24 wrote 'Federalnog Zakona o civilnim žrtvama rata' there, which is ZCZ (čl. 85). So the family
of the special category has item j) of the federal law beside the cantonal list. Čl. 86 is no clause 'osim ako': this is an inference. The list keeps its work for the families of other victims.

**The reading not taken.** With the list as a closed one and without čl. 86, the two would collide (`conflict_if_closed`).
-/

namespace BihLaw.Findings.Bih4334

open BihLaw

/-- A member of the close family (ZCZ čl. 11 st. 5) of a civilian victim of war. -/
structure Member where
  /-- the victim belongs to the special category (ZCZ čl. 10 st. 1 b) -/
  specialCategory : Bool

/-- Whether the member is given priority in employment. -/
structure Treatment where
  priority : Bool

def victimsLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)", article }

/-- ZCZ čl. 11 st. 4 with st. 1 j). -/
def federalRight : Norm Member Treatment :=
  { source := victimsLaw "čl. 11 st. 1 tač. j, st. 4", scope := fun m => m.specialCategory = true
    deontic := .permission fun _ t => t.priority = true }

/-- ZDK čl. 87 st. 2 read as a closed list: what it leaves out is refused. -/
def closedListAlone : Norm Member Treatment :=
  { source := cantonal "čl. 87 st. 2", scope := fun _ => True, deontic := .duty fun _ t => t.priority = false }

/-- The closed list with čl. 86: where the federal law gives the family the right, its rules apply too. -/
def closedList : Norm Member Treatment :=
  { closedListAlone with exceptions := [{ source := cantonal "čl. 86", holds := federalRight.scope }] }

/-- Even if the list is closed for the cantonal law, it does not reach the family to whom the federal law gives the right. -/
theorem not_genuine : ¬ GenuineConflict federalRight closedList := by
  rintro ⟨m, h⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h.1.1.1⟩) h

/-- The closed list keeps a field of its own: the families of other victims. -/
theorem closed_list_for_others : closedList.applies ⟨false⟩ :=
  ⟨trivial, fun e he => by
    have he : e = { source := cantonal "čl. 86", holds := federalRight.scope } := List.mem_singleton.1 he
    subst he
    exact fun h => Bool.noConfusion h⟩

/-- ZDK čl. 87 st. 2 as it is worded: it gives the rights of its list, and says nothing of item h). -/
def openList : Norm Member Treatment :=
  { closedListAlone with deontic := .permission fun _ _ => True }

/-- Two articles that give rights never collide. -/
theorem not_genuine_if_open : ¬ GenuineConflict federalRight openList :=
  fun ⟨_, h⟩ => h.1.2.2

/-- Control: the closed list without čl. 86 would refuse what the federal law gives. -/
theorem conflict_if_closed : GenuineConflict federalRight closedListAlone :=
  ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4334
