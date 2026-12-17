import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0164 (rejected): health insurance of refugees only on a 'pravosnažna' grant (Pravilnik čl. 3 tač. a, čl. 6 st. 1) vs the right to health care of every refugee from the final ('konačno') grant (Zakon o azilu čl. 78 st. 1 tač. f, st. 4)

Texts read (formalized in MH-480):
* Zakon o azilu (Službeni glasnik BiH 11/16, 16/16; the Ispravka 16/16 applied), čl. 2 tač. e, čl. 51 st. 1,
  čl. 78 st. 1 tač. f and st. 4, čl. 81 st. 6.
* Pravilnik o načinu ostvarivanja zdravstvenog osiguranja osoba kojima je priznata međunarodna zaštita u Bosni i
  Hercegovini (Službeni glasnik BiH 16/17, 17/26; not an official consolidated text), the whole Pravilnik.
* Zakon o ministarstvima i drugim organima uprave Bosne i Hercegovine (Službeni glasnik BiH 5/03 … 83/17; the
  Parliamentary Assembly's unofficial consolidated text, čl. 12 checked against the amending acts in MH-479), čl. 12.

The window. A grant of refugee status 'konačno je'; an administrative action may be brought within 15 days and 'Tužba
ne odgađa izvršenje rješenja' (ZA čl. 51 st. 1). From delivery the person is a refugee (čl. 2 tač. e: 'stranac … kojem
je Ministarstvo sigurnosti BiH priznalo izbjeglički status') with the right to health care (čl. 78 st. 1 tač. f), and
'Pristup pravima iz stava (1) b), c), d), e), f), g) i h) ovog člana osigurava Ministarstvo za ljudska prava i
izbjeglice BiH' (čl. 78 st. 4). The Pravilnik insures only refugees granted status 'pravosnažnom odlukom' (čl. 3 tač. a),
and the MHRR pays contributions only for persons meeting čl. 4 and čl. 5 st. 2, which refer to čl. 3 (čl. 6 st. 1). So
until the grant becomes pravosnažna (at least 15 days, longer if an action is brought) the MHRR does not insure the
refugee under the Pravilnik. Earlier sessions (MH-458, MH-468) established that this window is real and that, beyond
emergency care, no provision read gives the uninsured refugee another route; they left open the one point this module
decides: does the Pravilnik leave the MHRR any lawful means of access other than its insurance?

Why the candidate is rejected. The collision needs the Pravilnik to be the only lawful means (`Reading.onlyMeans`: then
it collides with čl. 78 st. 4, and as a bylaw against its law no priority rule settles it, `onlyMeans_collides`,
`onlyMeans_unsettled`). No provision read says so:
* ZA čl. 78 st. 4 is a duty of result addressed to the MHRR itself ('osigurava pristup'); it names no means.
* ZA čl. 81 st. 6 gives the MHRR the power to adopt 'podzakonske akte kojima propisuje način pristupa i ostvarivanja
  prava' of čl. 78 st. 1 tač. b to h. It is a power (and duty) to regulate, in the plural, with no 'isključivo' or
  'samo'; it does not make the one act adopted under it the limit of the MHRR's duty.
* The MHRR is competent for 'briga o pravima i pitanjima izbjeglica i lica pod supsidijarnom zaštitom u BiH nakon
  utvrđivanja njihovog statusa' (ZMOU čl. 12 st. 1, the twelfth item). The status is determined ('utvrđen') by the
  grant, which is konačno and enforceable on delivery (ZA čl. 51 st. 1). The Pravilnik's preamble names this very item
  ('člana 12. stav (1) tačka 12)') as its basis: the Pravilnik is one measure taken under that competence, not a limit
  on it. (The consolidated text prints 'briga o pravima'; the copy of 59/09, which wrote the item, 'staranje o
  pravima': the same meaning; MH-479, corpus meta.json.)
* The Pravilnik itself governs one means: 'uslovi i način ostvarivanja zdravstvenog osiguranja na osnovu kojeg osoba …
  ostvaruje pravo na zdravstvenu zaštitu' (čl. 1). Its list of insured persons (čl. 3) and the contribution duty
  (čl. 6 st. 1) say nothing of access by other means, and no article forbids it.

Read as written (`Reading.asWritten`), the Pravilnik at its strongest forbids the MHRR to insure under it a refugee whose
grant is not yet pravosnažna. The MHRR then honours both it and čl. 78 st. 4 by giving access another way (bearing the
cost of care, or a further act under čl. 81 st. 6), which falls within its competence of ZMOU čl. 12 st. 1
(`careOtherwise_lawful`); so the two never collide (`compatible`, `no_genuine`). What remains is that the MHRR has
adopted no such other means: the instrument of čl. 81 st. 6 does not reach the window. That is a failure to implement
the law, not a defect of the text (`docs/method.md`, `gap`, "Not this kind").

Modelling choices.
* Situation: a foreigner to whom the Ministry of Security granted refugee status (čl. 41 st. 1 tač. a, čl. 43 st. 1)
  and the grant was delivered; whether it has become pravosnažna; whether the person is insured on another basis
  (Pravilnik čl. 5 st. 1: work, social protection or another right that founds compulsory insurance). Subsidiary
  protection (čl. 3 tač. b) and family members (čl. 3 tač. c) are left out, for every norm alike.
* Conduct of the MHRR: whether it insures the person under the Pravilnik (registration, čl. 7, and contributions,
  čl. 6 st. 1), and whether it gives access to health care by another means.
* The Pravilnik's a contrario rule is written as a prohibition, the strongest reading of čl. 3 with čl. 6 st. 1 and
  čl. 9 st. 1 (the finding's title frames it as a permission not to insure; a prohibition to insure restricts the MHRR
  more, so if it leaves a conduct that honours the law, so does the permission).
* All three texts were in force together from the Pravilnik's entry into force (2017) on; no dating is needed. The
  Pravilnik's enactment date is left at the default: the two norms differ in rank, so posterior does not apply.
-/

namespace BihLaw.Findings.Bih0164

/-- A foreigner granted refugee status by the Ministry of Security. -/
structure Refugee where
  /-- The Ministry of Security granted refugee status (ZA čl. 41 st. 1 tač. a, čl. 43 st. 1) and the decision was
  delivered: it is konačno and enforceable (čl. 51 st. 1). -/
  granted : Bool
  /-- The grant has become pravosnažna: no action was brought within 15 days, or the court has decided (ZA čl. 51
  st. 1; ZUP BiH čl. 209b st. 3). -/
  pravosnazno : Bool
  /-- The person is compulsorily insured on another basis (Pravilnik čl. 5 st. 1). -/
  otherBasis : Bool
  deriving Repr

/-- What the Ministry for Human Rights and Refugees does for the person. -/
structure Conduct where
  /-- Insures the person under the Pravilnik: registers them (čl. 7) and pays the contribution (čl. 6 st. 1). -/
  insures : Bool
  /-- Gives access to health care by another means (bears the cost of care, or a further act under ZA čl. 81 st. 6). -/
  otherAccess : Bool
  deriving Repr

def srcZA (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o azilu", gazette := "Službeni glasnik BiH 11/16, 16/16",
    article }

def srcPravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o načinu ostvarivanja zdravstvenog osiguranja osoba kojima je priznata međunarodna zaštita u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 16/17, 17/26", article }

def srcZMOU (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o ministarstvima i drugim organima uprave Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 5/03, 42/03, 26/04, 42/04, 45/06, 88/07, 35/09, 59/09, 103/09, 87/12, 6/13, 19/16, 83/17",
    article }

/-- ZA čl. 78 st. 1 tač. f: "Izbjeglica i stranac pod supsidijarnom zaštitom imaju pravo na: … zadravstvenu zaštitu"
(so printed); st. 4: "Pristup pravima iz stava (1) b), c), d), e), f), g) i h) ovog člana osigurava Ministarstvo za
ljudska prava i izbjeglice BiH." Čl. 2 tač. e: a refugee is a foreigner "kojem je Ministarstvo sigurnosti BiH priznalo
izbjeglički status"; čl. 51 st. 1: the grant "konačno je … Tužba ne odgađa izvršenje rješenja."

Conditions encoded: refugee status granted by a delivered (konačno) decision. Compliant: the MHRR ensures access to
health care, by insuring the person, by another means, or because the person is already insured on another basis. -/
def lawAccess : Norm Refugee Conduct :=
  { source := srcZA "čl. 78 st. 4"
    scope := fun s => s.granted = true
    deontic := .duty fun s c => c.insures = true ∨ c.otherAccess = true ∨ s.otherBasis = true }

/-- How the Pravilnik is read in the window: as written (it governs insurance under it), or, with ZA čl. 81 st. 6, as
the only lawful means of access to the right of čl. 78 st. 1 tač. f. -/
inductive Reading where
  /-- Čl. 3 with čl. 6 st. 1 a contrario: no insurance under the Pravilnik before the grant is pravosnažna. -/
  | asWritten
  /-- As above, and the MHRR may give no access by any other means (the reading the conflict needs). -/
  | onlyMeans
  deriving Repr, DecidableEq

/-- Pravilnik čl. 3 tač. a: "Osobe koje ostvaruju pravo na zdravstveno osiguranje u skladu s ovim pravilnikom i
važećim zakonima u BiH i međunarodnim sporazumima u ovoj oblasti su: a) stranci kojima je priznat izbjeglički status
pravosnažnom odlukom Ministarstva sigurnosti BiH na osnovu člana 43. stav (1) Zakona o azilu"; čl. 6 st. 1:
"Ministarstvo uplaćuje doprinos za obavezno zdravstveno osiguranje za osiguranike koji ispunjavaju uslove iz člana 4. i
člana 5. stav (2) ovog pravilnika." (čl. 4 and čl. 5 st. 2 refer to the persons of čl. 3; so does čl. 9 st. 1.)

Conditions encoded: refugee status granted, the grant not yet pravosnažna (a contrario). Compliant (`asWritten`): the
MHRR does not insure the person under the Pravilnik; (`onlyMeans`) nor gives access by another means. -/
def pravilnik (r : Reading) : Norm Refugee Conduct :=
  { source := srcPravilnik "čl. 3 tač. a"
    scope := fun s => s.granted = true ∧ s.pravosnazno = false
    deontic := .duty fun _ c =>
      match r with
      | .asWritten => c.insures = false
      | .onlyMeans => c.insures = false ∧ c.otherAccess = false }

/-- ZMOU čl. 12 st. 1: "Ministarstvo za ljudska prava i izbjeglice nadležno je za: … briga o pravima i pitanjima
izbjeglica i lica pod supsidijarnom zaštitom u BiH nakon utvrđivanja njihovog statusa". The Pravilnik's preamble
names this item ("člana 12. stav (1) tačka 12)") as its basis.

Conditions encoded: refugee status determined, read as granted by the konačno decision (ZA čl. 51 st. 1). Allowed:
the MHRR acts to give the refugee access to the right (here, access to health care by a means other than insurance). -/
def competence : Norm Refugee Conduct :=
  { source := srcZMOU "čl. 12 st. 1"
    scope := fun s => s.granted = true
    deontic := .permission fun _ c => c.otherAccess = true }

/-- The candidate's witness: a refugee whose grant was delivered and is still open to an administrative action (or an
action is pending), not working, receiving no social assistance, with no other basis of insurance. -/
def witness : Refugee := { granted := true, pravosnazno := false, otherBasis := false }

/-- On the reading the conflict needs, the Pravilnik collides with ZA čl. 78 st. 4 in the window: the MHRR may neither
insure the refugee nor give access otherwise, and the law requires one of the two. -/
theorem onlyMeans_collides : Collide (pravilnik .onlyMeans) lawAccess witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun c ⟨⟨hi, ho⟩, h⟩ => by
      rcases h with h | h | h
      · rw [hi] at h; exact Bool.noConfusion h
      · rw [ho] at h; exact Bool.noConfusion h
      · exact Bool.noConfusion h⟩

/-- … and, a bylaw against its law with no yielding clause in either, no reconciling rule would settle it. -/
theorem onlyMeans_unsettled :
    ¬ Settled (pravilnik .onlyMeans) lawAccess ∧ ¬ Settled lawAccess (pravilnik .onlyMeans) :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The conduct the text leaves the MHRR: no insurance under the Pravilnik, access to health care by another means. -/
def careOtherwise : Conduct := { insures := false, otherAccess := true }

/-- For every refugee in the window, `careOtherwise` meets ZA čl. 78 st. 4, meets the Pravilnik as written, and lies
within the MHRR's competence of ZMOU čl. 12 st. 1. -/
theorem careOtherwise_lawful (s : Refugee) (hs : s.granted = true) :
    (lawAccess.applies s ∧ (match lawAccess.deontic with
        | .duty f => f s careOtherwise | .permission _ => False)) ∧
    (match (pravilnik .asWritten).deontic with
        | .duty f => f s careOtherwise | .permission _ => False) ∧
    (competence.applies s ∧ (match competence.deontic with
        | .permission p => p s careOtherwise | .duty _ => False)) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hs, Or.inr (Or.inl rfl)⟩, rfl,
    ⟨Norm.applies_of_no_exceptions rfl hs, rfl⟩⟩

/-- Read as written, the Pravilnik never collides with ZA čl. 78 st. 4: in every situation `careOtherwise` honours
both. -/
theorem compatible (s : Refugee) : ¬ Collide (pravilnik .asWritten) lawAccess s :=
  fun ⟨_, _, h⟩ => h careOtherwise ⟨rfl, Or.inr (Or.inl rfl)⟩

/-- So, on the reading the text supports, there is no genuine conflict in any situation. -/
theorem no_genuine (s : Refugee) : ¬ GenuineConflictAt (pravilnik .asWritten) lawAccess s :=
  fun h => compatible s h.1

end BihLaw.Findings.Bih0164
