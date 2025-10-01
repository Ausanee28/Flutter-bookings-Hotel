from django.contrib import admin
from .models import Hotel, RoomType, Booking # 1. Import the models you created

# 2. Register your models here so they appear on the admin site.
admin.site.register(Hotel)
admin.site.register(RoomType)
admin.site.register(Booking)