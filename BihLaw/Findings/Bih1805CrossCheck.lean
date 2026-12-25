import BihLaw.Defeasible

/-!
# BIH-1805: independent cross-check (MH-1620)

Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 107 st. 6 and čl. 11 st. 9 against čl. 121
st. 1, čl. 119 st. 2 and čl. 117 st. 2 of the Krivični zakon FBiH: a convicted person as member of a school board or
founder of a school.

Written from the claim and the articles in `corpus/` only, before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih1805CrossCheck

/-- The two positions the claim is about. -/
inductive Uloga where
  | clanSkolskogOdbora
  | osnivacSkole
  deriving DecidableEq

/-- What the court pronounced: the punishments of čl. 41 KZ FBiH ('kazna zatvora', 'kazna dugotrajnog
zatvora', 'novčana kazna'), and the outcomes čl. 117 st. 2 lists beside the fine ('sudska opomena',
'uvjetna osuda', 'učinitelj oslobođen kazne'). Prison in months. -/
inductive Sankcija where
  | zatvor (mjeseci : Nat)
  | dugotrajniZatvor
  | novcanaKazna
  | sudskaOpomena
  | uvjetnaOsuda
  | oslobodjenKazne
  deriving DecidableEq

/-- A convicted person who seeks the position. -/
structure Lice where
  uloga : Uloga
  fizickoLice : Bool
  pravosnazna : Bool
  /-- Djelo je propisano Krivičnim zakonom Federacije BiH. -/
  djeloIzKZ : Bool
  /-- Djelo je propisano drugim zakonom u Federaciji (čl. 14 st. 1 KZ FBiH). -/
  djeloIzDrugogZakonaFederacije : Bool
  /-- Najviša kazna zatvora koja se za djelo može izreći, u mjesecima. -/
  zaprijecenaKazna : Nat
  sankcija : Sankcija
  /-- Kazna je izdržana (izvršena), oproštena ili zastarjela; kod uvjetne osude: isteklo je vrijeme
  provjeravanja; kod oslobođenja od kazne: presuda je pravosnažna. -/
  zavrseno : Bool
  /-- Mjeseci protekli od tog dana. -/
  mjeseciOdZavrsetka : Nat
  novoDjelo : Bool
  /-- Jedno od djela iz čl. 125 st. 4 čija se osuda ne briše. -/
  djeloCijaSeOsudaNeBrise : Bool
  /-- Traje novi postupak, mjera sigurnosti ili neizvršeno oduzimanje koristi (čl. 125 st. 5 i 6). -/
  smetnjaBrisanju : Bool
  /-- Brisanje odlukom suda (čl. 125 st. 2), amnestijom ili pomilovanjem (čl. 122 st. 1, čl. 123 st. 1). -/
  brisanjeOdlukom : Bool
  /-- Na snazi je sigurnosna mjera koja ograničava ovo pravo. -/
  sigurnosnaMjera : Bool
  /-- Ispunjeni su svi drugi uslovi za ovu ulogu, osim neosuđivanosti. -/
  ostaliUslovi : Bool

inductive Ponasanje where
  | preuzimaUlogu
  | nePreuzimaUlogu
  deriving DecidableEq

/-- The period of čl. 125 st. 1 after which a conviction is deleted by force of law, in months: release from
punishment and a suspended sentence one year; a fine and prison up to one year three years; prison over one to
three years five years; over three to five years ten years; over five to ten years fifteen years. `none`: no
deletion by force of law (over ten years only by a court, st. 2; long-term prison never, st. 4; the article
gives no period for a judicial reprimand). -/
def rokBrisanja : Sankcija → Option Nat
  | .oslobodjenKazne => some 12
  | .uvjetnaOsuda => some 12
  | .novcanaKazna => some 36
  | .zatvor m =>
    if m ≤ 12 then some 36 else if m ≤ 36 then some 60 else if m ≤ 60 then some 120
    else if m ≤ 120 then some 180 else none
  | .dugotrajniZatvor => none
  | .sudskaOpomena => none

/-- The conviction is deleted (čl. 125 st. 1 to 6 KZ FBiH). -/
def obrisana (s : Lice) : Bool :=
  s.brisanjeOdlukom ||
    (s.zavrseno && !s.novoDjelo && !s.djeloCijaSeOsudaNeBrise && !s.smetnjaBrisanju &&
      match rokBrisanja s.sankcija with
      | some r => decide (r ≤ s.mjeseciOdZavrsetka)
      | none => false)

/-- A deleted conviction no longer counts, also for the cantonal condition: "Brisanjem osude iz kaznene
evidencije pod uslovima iz st. (1) do (3) ovog člana počinitelj krivičnog djela smatra se neosuđivanim." -/
def brisanje : Exception Lice where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := "čl. 125 st. 7" }
  holds s := obrisana s = true

/-- What the cantonal law requires of the conviction. For the
school board the measure is the punishment that can be pronounced for the offence (at least one year of prison), whatever was
pronounced; for the founder the prison sentence pronounced (three months or more). A suspended sentence, which only determines a
punishment that is not executed, is left out for the founder: the reading narrower for the bar. -/
def obuhvacenaOsuda (s : Lice) : Bool :=
  s.fizickoLice &&
    match s.uloga with
    | .clanSkolskogOdbora => decide (12 ≤ s.zaprijecenaKazna)
    | .osnivacSkole => s.pravosnazna &&
        match s.sankcija with
        | .zatvor m => decide (3 ≤ m)
        | .dugotrajniZatvor => true
        | _ => false

/-- Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo čl. 107 st. 6: "U školskom odboru ne može
se dozvoliti angažman licu za koje se odgovarajućom medicinskom procedurom utvrdi da je: alkoholičar, ovisnik o
narkoticima, kao i lice osuđivano za krivična djela za koja se može izreći kazna zatvora u trajanju od najmanje jedne
godine." Čl. 11 st. 9: "Osnivač škole ne može biti fizičko lice pravosnažno osuđeno za krivično djelo na kaznu
zatvora u trajanju od tri mjeseca i duže." The medical bars of čl. 107 are bars of their own (`ostaliUslovi`). In force on the
eighth day from 11 July 2024 (čl. 141). -/
def zabrana : Norm Lice Ponasanje where
  source := {
    jurisdiction := .canton "Sarajevo"
    rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24"
    article := "čl. 107 st. 6, čl. 11 st. 9" }
  enacted := 20240719
  scope s := obuhvacenaOsuda s = true
  exceptions := [brisanje]
  deontic := .duty fun _ c => c = .nePreuzimaUlogu

/-- No legal consequence of the conviction can (any longer) bar the person: either the punishment was only a fine,
or there was a reprimand, a suspended sentence or release from punishment (čl. 117 st. 2, no consequence ever
arises), or prison was served, pardoned or time-barred more than ten years ago (čl. 119 st. 2). -/
def bezPravnihPosljedica (s : Lice) : Bool :=
  match s.sankcija with
  | .zatvor _ => s.zavrseno && decide (120 < s.mjeseciOdZavrsetka)
  | .dugotrajniZatvor => s.zavrseno && decide (120 < s.mjeseciOdZavrsetka)
  | _ => true

/-- Čl. 121 st. 1 KZ FBiH: "osim onih koja su im ograničena sigurnosnom mjerom". -/
def sigurnosna : Exception Lice where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := "čl. 121 st. 1" }
  holds s := s.sigurnosnaMjera = true

/-- Krivični zakon FBiH, čl. 121 st. 1: "Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne
dugotrajnog zatvora, osuđene osobe uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva
prava, osim onih koja su im ograničena sigurnosnom mjerom ili nastupanjem pravne posljedice osude."
Čl. 119 st. 2: "Pravne posljedice osude koje se sastoje u zabrani sticanja određenih prava traju najduže deset godina
od dana izdržane, oproštene ili zastarjele kazne, ako za pojedine pravne posljedice nije zakonom propisano kraće
trajanje." Čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena
novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."

The bar is a legal consequence of a conviction that consists in a ban on acquiring a right (čl. 118 st. 2 tač. a: 'zabrana
vršenja određenih poslova ili funkcija … u drugim pravnim osobama', the school board; tač. c: approvals 'koja se izdaju
odlukom organa vlasti', the founder, who needs a 'rješenje Ministarstva', čl. 11 st. 1).

The conditions: a final conviction (čl. 119 st. 1) of a natural person (legal persons have their own rules, glava XIV) for
an offence under a law in the Federation, the criminal code or another (čl. 14 st. 1); no legal consequence in force; and
all other conditions for the position met, since čl. 121 removes only the obstacle of the conviction. In force 1 August 2003 (čl. 421). -/
def rehabilitacija : Norm Lice Ponasanje where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := "čl. 121 st. 1, čl. 119 st. 2, čl. 117 st. 2" }
  enacted := 20030801
  scope s := (s.fizickoLice && s.pravosnazna && (s.djeloIzKZ || s.djeloIzDrugogZakonaFederacije) &&
    bezPravnihPosljedica s && s.ostaliUslovi) = true
  exceptions := [sigurnosna]
  deontic := .permission fun _ c => c = .preuzimaUlogu

/-- Neither norm gives way to the other: one is of the canton, the other of the Federation, and neither text has a
clause on priority. -/
theorem nerijeseno : ¬ Settled rehabilitacija zabrana ∧ ¬ Settled zabrana rehabilitacija :=
  unsettled_of_order_ne (by simp [rehabilitacija, zabrana]) (fun h => h) (fun h => h)

/-- Wherever the conviction is one the canton counts, is not deleted, and čl. 117, 119 and 121 leave no bar, the
norms collide genuinely. -/
theorem sukob_u {s : Lice} (hz : zabrana.scope s) (ho : obrisana s = false)
    (hr : rehabilitacija.scope s) (hm : s.sigurnosnaMjera = false) :
    GenuineConflictAt rehabilitacija zabrana s := by
  refine ⟨⟨⟨hr, ?_⟩, ⟨hz, ?_⟩, .preuzimaUlogu, rfl, by simp⟩, nerijeseno⟩
  · intro e he
    have : e = sigurnosna := by simpa [rehabilitacija] using he
    subst this
    simp [sigurnosna, hm]
  · intro e he
    have : e = brisanje := by simpa [zabrana] using he
    subst this
    simp [brisanje, ho]

/-- Six years of prison for an offence under the KZ FBiH, served twelve years ago, no new offence. -/
def poslijeKazne (u : Uloga) : Lice where
  uloga := u
  fizickoLice := true
  pravosnazna := true
  djeloIzKZ := true
  djeloIzDrugogZakonaFederacije := false
  zaprijecenaKazna := 120
  sankcija := .zatvor 72
  zavrseno := true
  mjeseciOdZavrsetka := 144
  novoDjelo := false
  djeloCijaSeOsudaNeBrise := false
  smetnjaBrisanju := false
  brisanjeOdlukom := false
  sigurnosnaMjera := false
  ostaliUslovi := true

/-- The collision holds for every position of the claim. -/
theorem sukob_za_svaku_ulogu (u : Uloga) :
    GenuineConflictAt rehabilitacija zabrana (poslijeKazne u) := by
  cases u <;> exact sukob_u (by simp [zabrana, obuhvacenaOsuda, poslijeKazne]) (by decide)
    (by simp [rehabilitacija, bezPravnihPosljedica, poslijeKazne]) rfl

/-- The witness: a natural person sentenced to six years of prison for an offence under the KZ FBiH served the
sentence twelve years ago, has committed no new offence, is under no security measure and meets every other
condition. The ten years of čl. 119 st. 2 are over, so čl. 121 st. 1 lets the person acquire the right. The conviction
is deleted only after fifteen years (čl. 125 st. 1 tač. f), so the person still counts as convicted and the
cantonal law, which sets no time limit, bars them. -/
theorem conflict : GenuineConflict rehabilitacija zabrana :=
  ⟨poslijeKazne .clanSkolskogOdbora, sukob_za_svaku_ulogu .clanSkolskogOdbora⟩

/-- For the school board: a fine executed six months ago: čl. 117 st. 2 lets no legal consequence arise, the conviction is deleted only after
three years (čl. 125 st. 1 tač. c), and the cantonal bar applies meanwhile. -/
theorem sukob_odbor_novcana_kazna : GenuineConflictAt rehabilitacija zabrana
    { poslijeKazne .clanSkolskogOdbora with sankcija := .novcanaKazna, mjeseciOdZavrsetka := 6 } :=
  sukob_u (by simp [zabrana, obuhvacenaOsuda, poslijeKazne]) (by decide)
    (by simp [rehabilitacija, bezPravnihPosljedica, poslijeKazne]) rfl

/-- For the school board: a suspended sentence whose probation ended six months ago: no legal consequence can arise (čl. 117 st. 2), and the
conviction is deleted one year after the probation (čl. 125 st. 1 tač. b). -/
theorem sukob_odbor_uvjetna_osuda : GenuineConflictAt rehabilitacija zabrana
    { poslijeKazne .clanSkolskogOdbora with sankcija := .uvjetnaOsuda, mjeseciOdZavrsetka := 6 } :=
  sukob_u (by simp [zabrana, obuhvacenaOsuda, poslijeKazne]) (by decide)
    (by simp [rehabilitacija, bezPravnihPosljedica, poslijeKazne]) rfl

/-- The founder's bar needs a prison sentence, so the branch of čl. 117 st. 2 (a fine, a suspended sentence) gives no
collision there: only the ten years of čl. 119 st. 2 do. -/
theorem osnivac_bez_sukoba_novcana_kazna {s : Lice} (hu : s.uloga = .osnivacSkole)
    (hs : s.sankcija = .novcanaKazna ∨ s.sankcija = .uvjetnaOsuda) :
    ¬ GenuineConflictAt rehabilitacija zabrana s := by
  intro h
  have hz : obuhvacenaOsuda s = true := h.1.2.1.1
  rcases hs with hs | hs <;> simp [obuhvacenaOsuda, hu, hs] at hz

/-- The limit of the finding: after a sentence of at most five years, with no new offence and no obstacle to deletion,
the conviction is deleted by the time the ten years are over, and the cantonal bar falls with it. -/
theorem bez_sukoba_do_pet_godina {s : Lice} {m : Nat} (hs : s.sankcija = .zatvor m) (hm : m ≤ 60)
    (hz : s.zavrseno = true) (ht : 120 < s.mjeseciOdZavrsetka) (hn : s.novoDjelo = false)
    (hd : s.djeloCijaSeOsudaNeBrise = false) (hb : s.smetnjaBrisanju = false) :
    ¬ GenuineConflictAt rehabilitacija zabrana s := by
  apply not_genuine_of_defeated
  refine Or.inr ⟨brisanje, by simp [zabrana], ?_⟩
  have h36 : 36 ≤ s.mjeseciOdZavrsetka := by omega
  have h60 : 60 ≤ s.mjeseciOdZavrsetka := by omega
  have h120 : 120 ≤ s.mjeseciOdZavrsetka := by omega
  show obrisana s = true
  unfold obrisana
  rw [hs, hz, hn, hd, hb]
  by_cases h1 : m ≤ 12
  · simp [rokBrisanja, h1, h36]
  · by_cases h2 : m ≤ 36
    · simp [rokBrisanja, h1, h2, h60]
    · simp [rokBrisanja, h1, h2, hm, h120]

end BihLaw.Findings.Bih1805CrossCheck
