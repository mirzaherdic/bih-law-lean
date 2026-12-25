import BihLaw.Defeasible

/-!
# BIH-1898: appeal against the refusal or seizure of a refugee's or stateless person's travel document: decided by the Council of Ministers (state travel documents law čl. 22 tač. a, 24 st. 2 tač. a) vs by the Appeals Council at the Council of Ministers (rulebooks 65/16 čl. 8 st. 2)

Formalized in MH-1391. The same clash for citizens' passports: BIH-1881 (MH-1382), read in the same way.

Zakon o putnim ispravama Bosne i Hercegovine (ZPI; 4/97 … 60/13).
* Čl. 22: 'Lice kojem je odbijen zahtjev za izdavanje putne isprave u smislu člana 21. ovog zakona ili iz drugih razloga ima pravo da: a) se žali Vijeću ministara Bosne i
  Hercegovine ako je o odbijanju zahtjeva odlučio nadležni organ Bosne i Hercegovine'.
* Čl. 24: 'Lice kojem je oduzeta putna isprava u smislu člana 23. ovog zakona ima pravo žalbe. O žalbi … odlučuje: a) Vijeće ministara Bosne i Hercegovine u slučaju kada je putnu
  ispravu izdao nadležni organ Bosne i Hercegovine'. Čl. 23 st. 1 tač. a, b: false information; letting another person use the document.
* Both speak of a 'lice', not a citizen, and the documents for refugees and stateless persons are travel documents 'u smislu ovog Zakona' (čl. 4 st. 3), issued by a body of BiH:
  the Ministry of Security (čl. 13 st. 4), for stateless persons now the Service for foreigners' affairs (Zakon o strancima čl. 42 st. 2).

Pravilnik o putnoj ispravi za izbjeglice and Pravilnik o putnoj ispravi za lice bez državljanstva (both 65/16) čl. 8 st. 2: the person 'kojoj je odbijen zahtjev … ili kojoj je putna
isprava oduzeta ili poništena iz razloga propisanih ovim pravilnikom može izjaviti žalbu Žalbenom Vijeću pri Vijeću ministara Bosne i Hercegovine'. Čl. 12 st. 1 tač. a, b
of both have the grounds of ZPI čl. 23 st. 1 tač. a, b.

**No later law moves the appeal.**
* Zakon o upravnom postupku (ZUP) čl. 215 st. 1 names the Appeals Council for decisions of the administrative bodies of BiH, but its čl. 214 st. 3 leaves the appeal body to the law of
  the field, and ZPI is that law. Proved in `Bih1881.lean` (`law_prevails_by_clause`, `laws_unsettled_without_clause`). A lawyer who holds that čl. 215 st. 1 replaced the
  rule of ZPI would find the rulebooks in accordance with the law. Čl. 215 st. 2, on units outside the seat of a body, gives way 'ako posebnim zakonom nije određen drugi organ'.
* The Zakon o azilu has no appeal at all, only court actions against the decisions it governs (čl. 43, 46, 51, 54, 67). The Zakon o strancima gives an appeal to the Ministry of Security act by
  act, and none in its chapter on travel documents (čl. 41 to 46), so ZPI applies.

**Are they two bodies?** Yes, as in BIH-1881: the Zakon o slobodi pristupa informacijama (61/23) čl. 5 st. 1 tač. r calls the Žalbeno vijeće a legal person for deciding appeals. If it were
the form in which the Council of Ministers decides, nothing would collide (`apart_if_one_body`).

Annulment (poništenje) is in the rulebooks only and is not claimed.
-/

namespace BihLaw.Findings.Bih1898

open BihLaw

inductive Holder where
  | refugee
  | stateless
  deriving DecidableEq, Repr

inductive Act where
  /-- the application was refused, on any ground -/
  | refusal
  /-- the document was seized for false information or for letting another person use it (ZPI čl. 23 st. 1 tač. a, b; rulebooks čl. 12 st. 1 tač. a, b) -/
  | seizure
  deriving DecidableEq, Repr

/-- A decision on a travel document of a refugee or stateless person by the body of BiH that issues it, under appeal. -/
structure Appealed where
  holder : Holder
  act : Act
  deriving DecidableEq, Repr

/-- The body that decides the appeal. -/
inductive Body where
  /-- Vijeće ministara Bosne i Hercegovine -/
  | councilOfMinisters
  /-- Žalbeno vijeće pri Vijeću ministara Bosne i Hercegovine -/
  | appealsCouncil
  deriving DecidableEq, Repr

/-- ZPI čl. 22 st. 1 tač. a for a refusal, čl. 24 st. 2 tač. a for a seizure (quoted above). Condition: that act, by a body of BiH (every situation). Compliant: the Council of
Ministers decides. -/
def law (k : Act) : Norm Appealed Body :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
        article := match k with
          | .refusal => "čl. 22 st. 1 tač. a"
          | .seizure => "čl. 24 st. 2 tač. a" }
    enacted := 19971231
    scope := fun a => a.act = k
    deontic := .duty fun _ b => b = .councilOfMinisters }

/-- Čl. 8 st. 2 of the rulebook for that holder (quoted above). Condition: a refusal or seizure under it. Compliant: the Appeals Council decides. -/
def rulebook (h : Holder) : Norm Appealed Body :=
  { source :=
      { jurisdiction := .state, rank := .bylaw,
        act := match h with
          | .refugee => "Pravilnik o putnoj ispravi za izbjeglice"
          | .stateless => "Pravilnik o putnoj ispravi za lice bez državljanstva",
        gazette := "Službeni glasnik BiH 65/16", article := "čl. 8 st. 2" }
    enacted := 20160910
    scope := fun a => a.holder = h
    deontic := .duty fun _ b => b = .appealsCouncil }

/-- The witnesses in words: a refugee whose application the Ministry of Security refused, a stateless person refused by the Service, and each of them after the document was seized
because another person used it. In all four cases the law sends the appeal to the Council of Ministers and the rulebook to the Appeals Council; one appeal cannot be
decided by both. -/
theorem conflict (h : Holder) (k : Act) : GenuineConflict (law k) (rulebook h) :=
  ⟨⟨h, k⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, fun _ hb => Body.noConfusion (hb.1.symm.trans hb.2)⟩,
    unsettled_of_rank_ne (by simp [law, rulebook]) (fun h => h) (fun h => h)⟩

/-- The reading **not** taken: the Appeals Council is the form in which the Council of Ministers decides appeals. -/
def lawOneBody (k : Act) : Norm Appealed Body := { law k with deontic := .duty fun _ b => b = .councilOfMinisters ∨ b = .appealsCouncil }

theorem apart_if_one_body (h : Holder) (k : Act) (a : Appealed) : ¬ Collide (lawOneBody k) (rulebook h) a :=
  fun ⟨_, _, hc⟩ => hc .appealsCouncil ⟨Or.inr rfl, rfl⟩

end BihLaw.Findings.Bih1898
