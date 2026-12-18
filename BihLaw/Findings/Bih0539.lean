import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0539: sanctions of a legal person that ceased its activity, claimed from its manager who took no measures to pay: subsidiary liability "neće proširiti na sankcije" unless he took part in the offence (Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 15 st. 3) vs liability "proširit će se na sankcije" for such managers (Zakon o postupku indirektnog oporezivanja čl. 23 st. 1 tač. d podtač. 1, with čl. 21 st. 5)

Zakon o postupku indirektnog oporezivanja (ZPIO; Službeni glasnik BiH 89/05, 100/13; 100/13 changed only čl. 10, 11
and 52) and the UIO Director's Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik
BiH 35/20, no amendments), adopted under Zakon o postupku prinudne naplate indirektnih poreza čl. 23 st. 3 ("UIO je
ovlašten da donosi propise za daljnje provođenje prinudne naplate indirektnih poreza"). ZPIO čl. 23 st. 3 leaves the
procedure of subsidiary liability to the rules on enforced collection, not its extent. Formalized in MH-563.

ZPIO čl. 21 st. 5: "Odgovornost se neće proširiti na sankcije, osim ako nije drugačije propisano zakonom."
ZPIO čl. 23 st. 1: "Supsidijarnu odgovornost za obavezu duga indirektnog poreza, pored odgovornosti propisane u članu
22. stav (1) tačka a) ovog zakona, imaju stvarni i pravni upravnik pravnog lica koji: a) nisu preduzeli odgovarajuće
mjere koje su u njihovoj nadležnosti kako bi učinili da pravno lice poštuje obaveze indirektnih poreza, b) su izričito
ili prećutno odobrili podređenima nepoštovanje obaveza po osnovu indirektnih poreza , c) su sklopili ugovore koji
olakšavaju nepoštovanje obaveza po osnovu indirektnih poreza, d) odgovornost iz stava (1) ovog člana proširit će se na
sankcije za: 1) stvarne i pravne upravnike pravnih lica koja su prekinula svoje djelatnosti ako upravnik nije preduzeo
odgovarajuće mjere za plaćanje neplaćene obaveze ili je sklopio bilo kakve ugovore ili preduzeo mjere koje su
prouzrokovale neplaćanje. Odgovornost će se proširiti samo na one neplaćene obaveze u momentu prekida djelatnosti,
2) … 3) …"
Rulebook čl. 15 st. 3: "Supsidijarna odgovornost se neće proširiti na sankcije izrečene glavnom dužniku, osim ukoliko
sankcija nije izrečena zbog učešća supsidijarno odgovornog lica u činjenju prekršaja." (The "nije" after "osim
ukoliko" is the expletive negation: the exception is a sanction that *was* imposed because of the person's
participation, as čl. 13 st. 7 says for joint liability.)

**The reading of čl. 23 st. 1 tač. d** (`Reading`). Tač. d is a sentence placed as a fourth point of the list of
managers "koji …", so it is not a fourth kind of manager. Two readings are open:
* `extendsLiability`: tač. d extends to sanctions the liability "iz stava (1)", that of the managers of tač. a–c,
  for the persons of podtač. 1–3. A manager of podtač. 1 then answers for sanctions only if he is also liable under
  tač. a, b or c.
* `furtherPersons`: podtač. 1–3 name further subsidiarily liable persons, whose liability covers sanctions.
On either reading the witness below (a director who is liable under tač. a and meets podtač. 1) answers for the
sanction under the law; the first reading has the narrower scope, so `conflict` uses it and `conflict_furtherPersons`
gives the other.

**ZPIO čl. 107** (sanctions chapter) does not take this away. Its st. 2 lists as subsidiarily liable "stvarni i pravni
upravnici (predstavnici) pravnih lica ako: a) … b) … c) …", the managers of čl. 23 st. 1 tač. a–c, without tač. d; it
says nothing of the extent of their liability, and no word of it excludes sanctions or repeals čl. 23 st. 1 tač. d.
Its st. 4 (heirs of a deceased natural person) and st. 5 (successors of liquidated entities, under čl. 20) concern
other persons. Read as a rule on who answers for sanctions, st. 2 would widen the liability for sanctions, not narrow
it.

Modelling choices.
* Situation: the UIO claims from a natural person, as subsidiarily liable, a sanction imposed on a legal person, the
  principal debtor. Conduct: whether the UIO includes the sanction in what it claims from the person (the decision on
  subsidiary liability and its enforcement).
* The law's provision is a permission: the liability "proširit će se na sankcije", so the UIO may claim the sanction
  (ZPIO čl. 21 st. 7: "ukupan iznos duga može se potraživati od bilo kojeg lica"). Claiming subsidiary liability needs
  the insolvency of the principal debtor and of the jointly liable persons to be declared (ZPIO čl. 21 st. 6), which
  the law norm's scope requires. čl. 21 st. 5 is the general rule podtač. 1 departs from by its own "osim ako nije
  drugačije propisano zakonom"; it is not modelled as a norm.
* The rulebook's provision is a prohibition (a duty not to include the sanction), its "osim ukoliko" an `Exception`
  (participation in the offence). Who is a "supsidijarno odgovorno lice" in the rulebook is the person "iz člana 23.
  Zakona o postupku indirektnog oporezivanja" (čl. 15 st. 1), so on each reading of tač. d.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`. *Lex superior* names the law (`law_prevails`), which
  decides which norm to apply but does not settle the collision: the rulebook is unlawful where it collides.
-/

namespace BihLaw.Findings.Bih0539

open BihLaw

/-- A sanction imposed on a legal person, claimed from a natural person as subsidiarily liable. -/
structure Situation where
  /-- the principal debtor is a legal person ("pravno lice") -/
  legalPerson : Bool
  /-- the person is a de facto or legal manager of it ("stvarni i pravni upravnik") -/
  manager : Bool
  /-- the manager falls under ZPIO čl. 23 st. 1 tač. a, b or c (no measures within his competence to make the legal
  person meet its indirect-tax obligations; approving non-compliance; contracts facilitating it) -/
  groundAtoC : Bool
  /-- the legal person ceased its activity ("pravnih lica koja su prekinula svoje djelatnosti") -/
  ceasedActivity : Bool
  /-- the manager did not take appropriate measures to pay the unpaid obligation ("nije preduzeo odgovarajuće mjere
  za plaćanje neplaćene obaveze") -/
  noMeasuresToPay : Bool
  /-- the manager concluded contracts or took measures that caused the non-payment ("je sklopio bilo kakve ugovore
  ili preduzeo mjere koje su prouzrokovale neplaćanje") -/
  causedNonPayment : Bool
  /-- what is claimed is a sanction imposed on the principal debtor ("sankcije izrečene glavnom dužniku") -/
  sanctionOnDebtor : Bool
  /-- the sanction was unpaid at the moment the activity ceased ("samo na one neplaćene obaveze u momentu prekida
  djelatnosti") -/
  unpaidAtCessation : Bool
  /-- the insolvency of the principal debtor and of the jointly liable persons is declared (ZPIO čl. 21 st. 6) -/
  insolvencyDeclared : Bool
  /-- the sanction was imposed because of the person's participation in committing the offence -/
  tookPartInOffence : Bool

/-- The two readings of ZPIO čl. 23 st. 1 tač. d (module header). -/
inductive Reading where
  | extendsLiability
  | furtherPersons
  deriving DecidableEq

/-- ZPIO čl. 23 st. 1 tač. d podtač. 1, first sentence: the manager's conditions. -/
def Podtac1 (s : Situation) : Prop :=
  s.legalPerson = true ∧ s.manager = true ∧ s.ceasedActivity = true ∧
    (s.noMeasuresToPay = true ∨ s.causedNonPayment = true)

/-- A subsidiarily liable person under ZPIO čl. 23, on each reading of tač. d. -/
def LiableUnder23 : Reading → Situation → Prop
  | .extendsLiability, s => s.legalPerson = true ∧ s.manager = true ∧ s.groundAtoC = true
  | .furtherPersons, s => (s.legalPerson = true ∧ s.manager = true ∧ s.groundAtoC = true) ∨ Podtac1 s

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- ZPIO čl. 23 st. 1 tač. d podtač. 1 (quoted in the module header), with čl. 21 st. 5 and 6.

Conditions encoded, joined: on the reading `extendsLiability`, the person is liable under tač. a–c ("odgovornost iz
stava (1) ovog člana"); a manager of a legal person that ceased its activity; he took no measures to pay, or caused
the non-payment ("ili"); a sanction imposed on the legal person; unpaid at the cessation (second sentence); the
insolvency of the principal debtor and the jointly liable persons declared (čl. 21 st. 6). No exception is written
elsewhere. Allowed: the UIO claims the sanction from the person. `enacted` is left unset: the publication day of
89/05 is not in `corpus/`, and *posterior* does not reach across ranks. -/
def extendsAt (r : Reading) : Norm Situation Bool :=
  { source := lawSrc "čl. 23 st. 1 tač. d podtač. 1",
    scope := fun s => (r = .extendsLiability → s.groundAtoC = true) ∧ Podtac1 s ∧
      s.sanctionOnDebtor = true ∧ s.unpaidAtCessation = true ∧ s.insolvencyDeclared = true,
    deontic := .permission fun _ claim => claim = true }

/-- Rulebook čl. 15 st. 3 (quoted in the module header).

Conditions encoded: the person is subsidiarily liable under ZPIO čl. 23 (as čl. 15 st. 1 names him, on reading `r`);
what is claimed is a sanction imposed on the principal debtor. Exception ("osim ukoliko"): the sanction was imposed
because of the person's participation in the offence. Compliant: the sanction is not claimed from the person. -/
def noSanctionsAt (r : Reading) : Norm Situation Bool :=
  { source := rulebookSrc "čl. 15 st. 3",
    enacted := 20200627,
    scope := fun s => LiableUnder23 r s ∧ s.sanctionOnDebtor = true,
    exceptions := [{ source := rulebookSrc "čl. 15 st. 3", holds := fun s => s.tookPartInOffence = true }],
    deontic := .duty fun _ claim => claim = false }

/-- The norms on the reading the finding states first. -/
def extendsToSanctions : Norm Situation Bool := extendsAt .extendsLiability
def noSanctions : Norm Situation Bool := noSanctionsAt .extendsLiability

/-- The witness: a company registered for VAT ceases its activity owing VAT and a fine the UIO imposed on it for an
offence. Its director did not see to it that the company met its indirect-tax obligations (tač. a) and took no
measures to pay the unpaid obligation (podtač. 1); he took no part in the offence. The insolvency of the company is
declared (it has no jointly liable persons). -/
def witness : Situation :=
  { legalPerson := true, manager := true, groundAtoC := true, ceasedActivity := true, noMeasuresToPay := true,
    causedNonPayment := false, sanctionOnDebtor := true, unpaidAtCessation := true, insolvencyDeclared := true,
    tookPartInOffence := false }

theorem collideAt (r : Reading) : Collide (extendsAt r) (noSanctionsAt r) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨fun _ => rfl, ⟨rfl, rfl, rfl, .inl rfl⟩, rfl, rfl, rfl⟩,
    ⟨?_, ?_⟩, true, rfl, fun h => Bool.noConfusion h⟩
  · cases r
    · exact ⟨⟨rfl, rfl, rfl⟩, rfl⟩
    · exact ⟨.inl ⟨rfl, rfl, rfl⟩, rfl⟩
  · intro e he
    simp [noSanctionsAt] at he
    subst he
    exact fun h => Bool.noConfusion h

/-- In the witness the law lets the UIO claim the fine from the director: his liability extends to sanctions
(čl. 23 st. 1 tač. d podtač. 1, the express departure čl. 21 st. 5 allows), the fine was unpaid when the company
ceased, and insolvency is declared. The rulebook forbids claiming it: he is a subsidiarily liable person under ZPIO
čl. 23 and the fine was not imposed for his participation in the offence. The rulebook is a bylaw of the law, neither
yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict extendsToSanctions noSanctions :=
  ⟨witness, collideAt .extendsLiability,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same on the reading that podtač. 1–3 name further subsidiarily liable persons. -/
theorem conflict_furtherPersons : GenuineConflict (extendsAt .furtherPersons) (noSanctionsAt .furtherPersons) :=
  ⟨witness, collideAt .furtherPersons,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* names the law as the norm to apply in the witness. -/
theorem law_prevails : Prevails extendsToSanctions noSanctions witness := by
  obtain ⟨ha, hb, _⟩ := collideAt .extendsLiability
  refine ⟨ha, hb, ⟨.superior, .inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Rank.noConfusion h.2.1
  | posterior => exact Rank.noConfusion h.2.1
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact Rank.noConfusion h
    · exact h
  | express =>
    rcases h with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Control: where the fine was imposed for the director's participation in the offence, the rulebook's exception
holds and there is no collision. -/
theorem no_collision_if_took_part (r : Reading) (s : Situation) (h : s.tookPartInOffence = true) :
    ¬ Collide (extendsAt r) (noSanctionsAt r) s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton_self _, h⟩

end BihLaw.Findings.Bih0539
