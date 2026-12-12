from alembic import op
from app.models.account import Account
revision = '110_accounts'
down_revision = None
branch_labels = None
depends_on = None

def upgrade():
    Account.__table__.create(op.get_bind(), checkfirst=True)

def downgrade():
    Account.__table__.drop(op.get_bind())
