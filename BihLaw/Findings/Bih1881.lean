import BihLaw.Defeasible

/-!
# BIH-1881: appeal against the Ministry of Civil Affairs' refusal of a passport: decided by the Council of Ministers (state Zakon o putnim ispravama čl. 22 tač. a) vs by the Appeals Council at the Council of Ministers (rulebook 55/09 čl. 4)

Formalized in MH-1382. State Zakon o putnim ispravama Bosne i Hercegovine (ZPI; 4/97 … 60/13), Pravilnik o postupku izdavanja pasoša državljaninu kojemu pasoš
nije izdao entitet (Službeni glasnik BiH 55/09, in force 22. 7. 2009) and state Zakon o upravnom postupku (ZUP; 29/02 … 53/16, in force 20. 10. 2002).

* ZPI čl. 22: 'Lice kojem je odbijen zahtjev za izdavanje putne isprave u smislu člana 21. ovog zakona ili iz drugih razloga ima pravo da: a) se žali Vijeću
  ministara Bosne i Hercegovine ako je o odbijanju zahtjeva odlučio nadležni organ Bosne i Hercegovine'. Čl. 14: the Ministry of Civil Affairs issues
  passports to citizens 'kojima pasoš nije izdao entitet'.
* Rulebook čl. 4: 'Na Odluku Ministarstva civilnih poslova Bosne i Hercegovine može se izjaviti žalba, Žalbenom vijeću pri Vijeću ministara Bosne i Hercegovine.'
* ZUP čl. 215 st. 1: 'O žalbi protiv prvostepenih rješenja organa uprave Bosne i Hercegovine odlučuje Žalbeno vijeće pri Vijeću ministara Bosne i Hercegovine.'
* ZUP čl. 214 st. 1, 3: the right of appeal against first-instance decisions of the state's bodies 'uređuje se zakonom Bosne i Hercegovine iz odgovarajuće upravne
  oblasti'; 'Zakonima iz st. 1. ovog člana određuje se i organ koji će rješavati po žalbi.' Čl. 3 applies the ZUP to what a special law leaves open.

**Does the ZUP displace ZPI čl. 22?** No.
* Čl. 214 st. 3 leaves the appeal body to the law of the field, and ZPI is that law. Read as the clause by which čl. 215 st. 1 gives way, it points to ZPI
  (`law_prevails_by_clause`), as *lex specialis* does; only *lex posterior* points to the ZUP, the very law that contains the clause.
* Against this: čl. 215 st. 2 and 3 repeat 'ako posebnim zakonom nije određen drugi organ', and st. 1 does not. Even then the ZUP does not simply win: ZPI is the
  earlier special law, the ZUP the later general one (`laws_unsettled_without_clause`), and the ZUP names no provision of ZPI among those it ends (čl. 294).
* Either way ZPI čl. 22 stands as law. The rulebook, issued to execute ZPI (čl. 14), cannot change it, and does not refer to the ZUP.
A lawyer who holds that ZUP čl. 215 st. 1 has replaced ZPI čl. 22 tač. a would find the rulebook in accordance with the law
(`zup_and_rulebook_agree`).

**Are they two bodies?** Yes. The state Zakon o slobodi pristupa informacijama (61/23) čl. 5 st. 1 tač. r calls the Žalbeno vijeće 'pravno je lice za rješavanje po žalbi u
drugostepenom postupku'; ZUP čl. 214 st. 4 speaks of decisions of the Council of Ministers itself. If the Appeals Council were the form in which the Council of
Ministers decides appeals, nothing would collide (`apart_if_one_body`). One appeal has one deciding body, as in BIH-1363.
-/

namespace BihLaw.Findings.Bih1881

open BihLaw

/-- A first-instance decision of an administrative body of BiH, under appeal. -/
structure Appealed where
  /-- it refuses an application for a travel document -/
  refusesTravelDocument : Bool
  /-- it was made by the Ministry of Civil Affairs in the procedure for a citizen whose entity issued no passport -/
  ministryAfterEntity : Bool
  deriving DecidableEq, Repr

/-- The body that decides the appeal. -/
inductive Body where
  /-- Vijeće ministara Bosne i Hercegovine -/
  | councilOfMinisters
  /-- Žalbeno vijeće pri Vijeću ministara Bosne i Hercegovine -/
  | appealsCouncil
  deriving DecidableEq, Repr

def zpiAct : String := "Zakon o putnim ispravama Bosne i Hercegovine"

/-- ZPI čl. 22 st. 1 tač. a (quoted above). Conditions: an application for a travel document was refused, on any ground, by a body of BiH (every
situation). Compliant: the Council of Ministers decides. -/
def law : Norm Appealed Body :=
  { source :=
      { jurisdiction := .state, rank := .law, act := zpiAct,
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
        article := "čl. 22 st. 1 tač. a" }
    enacted := 19971231
    scope := fun a => a.refusesTravelDocument = true
    deontic := .duty fun _ b => b = .councilOfMinisters }

/-- Rulebook čl. 4 with čl. 1 to 3 (quoted above). Condition: a decision of the Ministry in that procedure. Compliant: the Appeals Council decides. -/
def rulebook : Norm Appealed Body :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o postupku izdavanja pasoša državljaninu kojemu pasoš nije izdao entitet",
        gazette := "Službeni glasnik BiH 55/09", article := "čl. 4" }
    enacted := 20090722
    scope := fun a => a.ministryAfterEntity = true
    deontic := .duty fun _ b => b = .appealsCouncil }

/-- ZUP čl. 215 st. 1 (quoted above). Condition: a first-instance decision of an administrative body of BiH (every situation). `clause`: čl. 214 st. 3
('Zakonima iz st. 1. ovog člana određuje se i organ koji će rješavati po žalbi') is read as its giving way to the law of the field. -/
def zup (clause : Bool) : Norm Appealed Body :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article := "čl. 215 st. 1" }
    enacted := 20021020
    scope := fun _ => True
    yields := fun src => clause = true ∧ src.act = zpiAct
    deontic := .duty fun _ b => b = .appealsCouncil }

/-- The witness in words: a citizen refused a passport in an entity has used every remedy there and applies to the Ministry of Civil Affairs, which refuses
too. The law sends the appeal to the Council of Ministers, the rulebook to the Appeals Council; one appeal cannot be decided by both. -/
theorem conflict : GenuineConflict law rulebook :=
  ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Body.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by simp [law, rulebook]) (fun h => h) (fun h => h)⟩

theorem law_more_specific (c : Bool) : MoreSpecific law (zup c) :=
  ⟨fun _ _ => trivial, ⟨false, false⟩, trivial, by simp [law]⟩

/-- With čl. 214 st. 3 as the clause, the ZUP itself gives way to the travel document law. -/
theorem law_prevails_by_clause : PrevailsBy .express law (zup true) := Or.inl ⟨rfl, rfl⟩

/-- Without the clause the rules point opposite ways, so the ZUP does not settle the two laws in its own favour. -/
theorem laws_unsettled_without_clause : ¬ Settled law (zup false) ∧ ¬ Settled (zup false) law :=
  unsettled_specialis_posterior ⟨rfl, rfl, law_more_specific false⟩
    ⟨rfl, rfl, by simp [law, zup, zpiAct], by simp [law], by simp [law, zup]⟩

/-- On neither reading is the ZUP settled over ZPI čl. 22: *specialis* always points to ZPI. -/
theorem zup_never_settled (c : Bool) : ¬ Settled (zup c) law := fun h => h.2 .specialis ⟨rfl, rfl, law_more_specific c⟩

/-- If the ZUP had replaced ZPI čl. 22 tač. a, the rulebook would agree with the law in force. -/
theorem zup_and_rulebook_agree (c : Bool) (a : Appealed) : ¬ Collide (zup c) rulebook a := fun ⟨_, _, h⟩ => h .appealsCouncil ⟨rfl, rfl⟩

/-- The reading **not** taken: the Appeals Council is the form in which the Council of Ministers decides appeals. -/
def lawOneBody : Norm Appealed Body := { law with deontic := .duty fun _ b => b = .councilOfMinisters ∨ b = .appealsCouncil }

theorem apart_if_one_body (a : Appealed) : ¬ Collide lawOneBody rulebook a := fun ⟨_, _, h⟩ => h .appealsCouncil ⟨Or.inr rfl, rfl⟩

end BihLaw.Findings.Bih1881
