from django.db import models

class Hotel(models.Model):
    name = models.CharField(max_length=100)
    address = models.CharField(max_length=255)
    image_url = models.URLField(max_length=500, blank=True)

    def __str__(self):
        return self.name

class RoomType(models.Model):
    hotel = models.ForeignKey(Hotel, related_name='room_types', on_delete=models.CASCADE)
    name = models.CharField(max_length=50)
    price = models.DecimalField(max_digits=10, decimal_places=2)
    image_url = models.URLField(max_length=500, blank=True)

    def __str__(self):
        return f"{self.hotel.name} - {self.name}"

class Booking(models.Model):
    check_in_date = models.DateField()
    check_out_date = models.DateField()
    total_price = models.DecimalField(max_digits=10, decimal_places=2)
    created_at = models.DateTimeField(auto_now_add=True)
    booking_details = models.JSONField()

    def __str__(self):
        return f"Booking ID: {self.id} on {self.created_at.strftime('%Y-%m-%d')}"