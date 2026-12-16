alter session set "_oracle_script"=true;
create user Manager_User identified by 123;
create role Manager_Role;
grant create session, create user, ALTER USER to Manager_Role;
grant grant ANY PRIVILEGE TO Manager_Role;
grant SELECT ON SYS.V_$SESSION TO Manager_Role;
grant Manager_Role TO Manager_User; 