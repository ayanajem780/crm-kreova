# CRM kréova

CRM interne de kréova : tableau de bord, contacts, pipeline de deals, tâches, emploi du temps de l'équipe et analytics. Interface en français, montants en MAD.

- **Site** : un seul fichier `index.html` (aucune installation, aucun build).
- **Données** : base Supabase (gratuite), partagée en direct entre les membres de l'équipe.
- **Accès** : l'administratrice (Aya, seule à pouvoir le faire) autorise des adresses e-mail (page **Accès** du CRM) ; chaque personne crée ensuite elle-même son mot de passe avec « Première connexion ».

Tant que `config.js` n'est pas rempli, le site s'ouvre en **mode démonstration** (exemples non enregistrés).

## Mise en route

### 1. Créer la base Supabase
1. Aller sur https://supabase.com, créer un compte, puis **New project** (nom : `crm-kreova`, région : Europe).
2. Menu **SQL Editor** → **New query** → coller tout le contenu du fichier `supabase.sql` → **Run**.

### 2. Accès par e-mail (liste autorisée)
1. **SQL Editor** → **New query** → coller tout le contenu de `supabase-acces.sql` → **Run**.
   Les comptes existants gardent leur accès. L'adresse de l'administratrice est écrite dans ce fichier et dans `index.html` (`ADMIN_EMAIL`) : c'est la seule qui peut modifier la liste.
2. **Authentication** → **Sign In / Providers** → activer **Allow new users to sign up** (seuls les e-mails de la liste pourront créer un compte, le script SQL bloque les autres). Laisser **Confirm email** activé : la personne prouve que l'adresse est bien la sienne.
3. **Authentication** → **URL Configuration** : **Site URL** = l'adresse du CRM (ex. `https://ayanajem780.github.io/crm-kreova/`), et l'ajouter aussi dans **Redirect URLs**. C'est là que mènent les liens de confirmation et de « Mot de passe oublié ».

Ne jamais activer les inscriptions avant d'avoir lancé `supabase-acces.sql`.

### 3. Ajouter un membre
Dans le CRM, page **Accès** (visible seulement par l'administratrice) → **+ Autoriser un e-mail**.
Envoyer ensuite le lien du CRM à la personne : **Première connexion** → son e-mail → elle choisit son mot de passe → elle clique sur le lien de confirmation reçu.
**Retirer** coupe l'accès immédiatement.

### 4. Relier le site à la base
Menu **Project Settings** → **API** : copier **Project URL** et la clé **publishable**.
Dans `config.js`, remplacer `COLLEZ_ICI_PROJECT_URL` par l'URL et `COLLEZ_ICI_CLE_ANON_PUBLIC` par la clé (déjà fait pour le projet kréova).
Ne jamais utiliser une clé `secret` ou `service_role`.

### 5. Mettre en ligne sur Vercel
Sur https://vercel.com : **Add New** → **Project** → importer le dépôt `crm-kreova` → **Deploy** (aucun réglage à changer).

## Modifier le CRM
Les listes (étapes du pipeline, services, sources, horaires de l'emploi du temps) sont en haut du script dans `index.html`, section « Référentiels ».
