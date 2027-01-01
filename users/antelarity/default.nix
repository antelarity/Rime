{ ... }:
{
  den.users.antelarity = {
    fullName = "antelarity";
    secretsFile = ./secrets.yaml;
    passwordFile = ./password.yaml;
    passwordHashSecret = "primary_user_password_hash";
  };
}
