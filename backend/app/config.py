import os
from dotenv import load_dotenv

load_dotenv()


class Settings:
    PROJECT_NAME: str = "PECOX · API de Estaciones Inteligentes y SGC"
    VERSION: str = "1.0.0"
    SUPABASE_URL: str = os.getenv("SUPABASE_URL", "").strip()
    SUPABASE_KEY: str = os.getenv("SUPABASE_KEY", "").strip()
    DEFAULT_USER_ID: str = os.getenv(
        "DEFAULT_USER_ID",
        "00000000-0000-0000-0000-000000000001",
    )

    @property
    def has_supabase(self) -> bool:
        return bool(
            self.SUPABASE_URL
            and self.SUPABASE_KEY
            and "tu-proyecto" not in self.SUPABASE_URL
        )


settings = Settings()
