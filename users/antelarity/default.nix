{ ... }:
{
  den.users.antelarity = {
    fullName = "antelarity";
    secretsFile = ./secrets.yaml;
    passwordHashSecret = "primary_user_password_hash";
  };
}
