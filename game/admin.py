from django.contrib import admin
from django.db import models


class AdminUser(admin.ModelAdmin):
    name = models.CharField(max=20, min=3)
    moderation_actions = models.IntegerField()


admin.site.register(AdminUser)
