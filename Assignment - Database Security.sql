/*
create role GUEST_ROLE;
grant select on Address to GUEST_ROLE; -- this allows the role to select from only address
create role john login; -- User 1
create role kenny login; -- User 2
grant guest_role to kenny; 
grant guest_role to john;
alter role john password 'wguest';
alter role kenny password 'wguest';

CREATE VIEW Guest_Only_v AS
(SELECT
  "Number", initials, "Name", "Last Name", "Coming Ind",
  "Rsvped Ind", "Staying at Hotel Ind", "Received Gift Ind",
  "Gift Description", "Address Number", "Meal Code",
  "Table Number", "Guest Number", "Bride Indicator",
  "Shower Attendee Indictor", "Meal Known",
  "RSVP Comment", "Response Date"
FROM guest);

GRANT SELECT ON Guest_Only_v TO GUEST_ROLE;

GRANT SELECT (
  "Number", initials, "Name", "Last Name", "Coming Ind",
  "Rsvped Ind", "Staying at Hotel Ind", "Received Gift Ind",
  "Gift Description", "Address Number", "Meal Code",
  "Table Number", "Guest Number", "Bride Indicator",
  "Shower Attendee Indictor", "Meal Known",
  "RSVP Comment", "Response Date"
) ON guest TO GUEST_ROLE;
*/

--Start of Assignment
-- Creating the wedding_planner role As postgres user in the Wedding database
CREATE ROLE wedding_planner;

-- Granting SELECT access on the guest_coming_v to the wedding_planner role:
GRANT SELECT ON guest_coming_v TO wedding_planner;

-- Creating the rosie and rich users As postgres user in the Wedding database
CREATE ROLE rosie LOGIN; 
CREATE ROLE rich LOGIN; 

-- Granting the wedding_planner role to rosie and rich As postgres user in the Wedding database
GRANT wedding_planner TO rosie;
GRANT wedding_planner TO rich;

-- Passwords for suer rosie and rich
ALTER ROLE rosie PASSWORD 'wplanner';
ALTER ROLE rich PASSWORD 'wplanner';

-- Creating the View guest_coming_v:
CREATE VIEW guest_coming_v AS
SELECT
  "Number", initials, "Name", "Last Name", "Coming Ind",
  "Rsvped Ind", "Address Number", "Meal Code",
  "Table Number", "Guest Number", "Bride Indicator",
  "Shower Attendee Indictor", "Meal Known",
  "RSVP Comment", "Response Date"
FROM guest
WHERE "Coming Ind" = TRUE;

GRANT SELECT ON guest_coming_v TO wedding_planner;

/*
-- As postgres user in the Wedding database
REVOKE SELECT ON guest FROM wedding_planner;

GRANT SELECT ON guest TO wedding_planner;
*/

-- Granting SELECT access to specific columns on the guest table to the wedding_planner role
-- As postgres user in the Wedding database
GRANT SELECT (
  "Number", initials, "Name", "Last Name", "Coming Ind",
  "Rsvped Ind", "Address Number", "Meal Code",
  "Table Number", "Guest Number", "Bride Indicator",
  "Shower Attendee Indictor", "Meal Known",
  "RSVP Comment", "Response Date"
) ON guest TO wedding_planner;


-- Enabling Row-Level Security (RLS) on guest Table
ALTER TABLE guest ENABLE ROW LEVEL SECURITY;

-- Creating Row Level Security RLS Policy for wedding_planner Role
CREATE POLICY coming_guests_only ON guest
FOR SELECT TO wedding_planner
USING ("Coming Ind" = TRUE);

-- Check existing policies
SELECT * FROM pg_policies WHERE tablename = 'guest';


-- Executing as rosie in rosie server
SET ROLE rosie;

-- Accessing specific columns for guests marked as "Coming Ind" = TRUE
SELECT "Name", "Meal Code", "Coming Ind" FROM guest LIMIT 5;

-- Attempting access on restricted 
SELECT "Received Gift Ind" FROM guest;

-- Checking view contents only showing guests with "Coming Ind" = TRUE
SELECT COUNT(*) FROM guest_coming_v;
SELECT COUNT(*) FROM guest WHERE "Coming Ind" = TRUE;

-- Checking if RLS is enabled on guest table
SELECT relname, relrowsecurity FROM pg_class 
WHERE relname = 'guest' AND relkind = 'r';


-- Checking column privileges to only show empty for wedding_planner
SELECT grantee, column_name, privilege_type 
FROM information_schema.column_privileges 
WHERE table_name = 'guest' 
AND column_name IN ('Staying at Hotel Ind', 'Received Gift Ind', 'Gift Description')
AND grantee = 'wedding_planner';


-- Attempting to access restricted columns
SELECT "Staying at Hotel Ind" FROM guest LIMIT 1; 


-- Compare counts between methods 
SELECT 
    (SELECT COUNT(*) FROM guest_coming_v) AS view_count,
    (SELECT COUNT(*) FROM guest WHERE "Coming Ind" = TRUE) AS rls_count;

-- Verify no sensitive columns are exposed in either method
SELECT 
    (SELECT COUNT(*) FROM information_schema.columns 
     WHERE table_name = 'guest_coming_v'
     AND column_name IN ('Staying at Hotel Ind', 'Received Gift Ind', 'Gift Description')) AS view_sensitive_columns,
     
    (SELECT COUNT(*) FROM information_schema.column_privileges
     WHERE table_name = 'guest'
     AND grantee = 'wedding_planners'
     AND column_name IN ('Staying at Hotel Ind', 'Received Gift Ind', 'Gift Description')
     AND privilege_type = 'SELECT') AS rls_sensitive_column_access;

RESET ROLE 

